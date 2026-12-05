# Running bomify-ui

Ways to run [`bomify-ui`](../../docs/reference/bomify-ui.md), bomify's
experimental web UI, beside the PostgreSQL it keeps its search index
in:

- [`compose.yaml`](compose.yaml): Docker Compose, from this directory.
  Run [`generate-secrets.sh`](generate-secrets.sh) first; the file's
  header lists its settings.
- [`helm/bomify-ui`](helm/bomify-ui): a Helm chart. Its
  [`values.yaml`](helm/bomify-ui/values.yaml) documents its settings.

[Browsing packages in a web UI](https://platform-tooling.github.io/bomify/how-to/browsing-packages-in-a-web-ui/#run-it-in-a-container)
walks through both.
