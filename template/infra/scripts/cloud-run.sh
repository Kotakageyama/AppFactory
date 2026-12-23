#!/usr/bin/env bash
set -euo pipefail
if [[ -f .factory-state.json ]]; then
  echo 'ERROR: generation is incomplete. Resume make create from App Factory.' >&2
  exit 2
fi
command -v python3 >/dev/null || { echo 'ERROR: Python 3 is required.' >&2; exit 2; }
config=$(python3 infra/scripts/config.py config/app.yaml)
eval "$config"
command -v gcloud >/dev/null || { echo 'ERROR: gcloud is required.' >&2; exit 2; }
backend="$APP_NAME-backend"
front="$APP_NAME-front"
backend_account="$APP_NAME-run@$GCP_PROJECT.iam.gserviceaccount.com"
front_account="$APP_NAME-web@$GCP_PROJECT.iam.gserviceaccount.com"
project_args=(--project="$GCP_PROJECT")
run_args=("${project_args[@]}" --region="$GCP_REGION")
runtime_args=("${run_args[@]}" --platform=managed --cpu="$CPU" --memory="$MEMORY"
  --min-instances="$MIN_INSTANCES" --max-instances="$MAX_INSTANCES" --invoker-iam-check)

build_image() {
  local service=$1 context=$2 tag
  command -v git >/dev/null || { echo 'ERROR: git is required.' >&2; return 2; }
  tag=${IMAGE_TAG:-$(git rev-parse --short HEAD)}
  [[ "$tag" =~ ^[A-Za-z0-9_][A-Za-z0-9_.-]{0,127}$ ]] || { echo 'ERROR: invalid IMAGE_TAG' >&2; return 2; }
  image="$GCP_REGION-docker.pkg.dev/$GCP_PROJECT/$ARTIFACT_REPOSITORY/$service:$tag"
  gcloud builds submit --tag "$image" "${project_args[@]}" "$context"
}

service_url() {
  gcloud run services describe "$1" "${run_args[@]}" --format='value(status.url)'
}

case "${1:-}" in
  doctor)
    for tool in git make; do command -v "$tool" >/dev/null || { echo "ERROR: $tool is required." >&2; exit 2; }; done
    gcloud projects describe "$GCP_PROJECT" --format='value(projectId)' | grep -Fxq "$GCP_PROJECT"
    gcloud artifacts repositories describe "$ARTIFACT_REPOSITORY" --location="$GCP_REGION" "${project_args[@]}" >/dev/null
    for secret in "$DATABASE_SECRET" $COMMON_SECRETS; do gcloud secrets describe "$secret" "${project_args[@]}" >/dev/null; done
    for account in "$backend_account" "$front_account"; do
      gcloud iam service-accounts describe "$account" "${project_args[@]}" >/dev/null
    done
    echo 'OK   app configuration and cloud prerequisites'
    ;;
  deploy-backend)
    secrets="DATABASE_URL=$DATABASE_SECRET:latest"
    for secret in $COMMON_SECRETS; do secrets+=",$secret=$secret:latest"; done
    build_image "$backend" app
    gcloud run deploy "$backend" --image="$image" "${runtime_args[@]}" \
      --service-account="$backend_account" --no-allow-unauthenticated --update-secrets="$secrets"
    gcloud run services add-iam-policy-binding "$backend" "${run_args[@]}" \
      --member="serviceAccount:$front_account" --role=roles/run.invoker
    service_url "$backend"
    ;;
  deploy-front)
    backend_url=$(service_url "$backend")
    [[ "$backend_url" =~ ^https://[A-Za-z0-9.-]+$ ]] || { echo 'ERROR: missing or invalid backend URL. Run make deploy-backend first.' >&2; exit 2; }
    auth_flag=--no-allow-unauthenticated
    if [[ "$ALLOW_UNAUTHENTICATED" == true ]]; then auth_flag=--allow-unauthenticated; fi
    build_image "$front" front
    gcloud run deploy "$front" --image="$image" "${runtime_args[@]}" \
      --service-account="$front_account" "$auth_flag" --update-env-vars="BACKEND_URL=$backend_url"
    service_url "$front"
    ;;
  status|logs|destroy)
    result=0
    for service in "$front" "$backend"; do
      printf '\n%s\n' "$service"
      case "$1" in
        status) gcloud run services describe "$service" "${run_args[@]}" || result=$? ;;
        logs) gcloud run services logs read "$service" "${run_args[@]}" --limit=100 || result=$? ;;
        destroy) gcloud run services delete "$service" "${run_args[@]}" || result=$? ;;
      esac
    done
    exit "$result"
    ;;
  *) echo 'ERROR: unknown Cloud Run operation' >&2; exit 2 ;;
esac
