{{/* The chart's name, or nameOverride. */}}
{{- define "bomify-ui.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/* The release's resources' name: <release>-bomify-ui, or fullnameOverride. */}}
{{- define "bomify-ui.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else if contains (include "bomify-ui.name" .) .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name (include "bomify-ui.name" .) | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}

{{/* The chart's PostgreSQL's name. */}}
{{- define "bomify-ui.postgresql.fullname" -}}
{{- printf "%s-postgresql" (include "bomify-ui.fullname" .) | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "bomify-ui.labels" -}}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
app.kubernetes.io/name: {{ include "bomify-ui.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/version: {{ .Values.image.tag | default .Chart.AppVersion | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/* bomify-ui's pods. */}}
{{- define "bomify-ui.selectorLabels" -}}
app.kubernetes.io/name: {{ include "bomify-ui.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/component: server
{{- end }}

{{/* The chart's PostgreSQL's pod. */}}
{{- define "bomify-ui.postgresql.selectorLabels" -}}
app.kubernetes.io/name: {{ include "bomify-ui.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/component: postgresql
{{- end }}

{{- define "bomify-ui.image" -}}
{{- printf "%s:%s" .Values.image.repository (.Values.image.tag | default .Chart.AppVersion) }}
{{- end }}

{{- define "bomify-ui.postgresql.image" -}}
{{- printf "%s:%s" .Values.postgresql.image.repository .Values.postgresql.image.tag }}
{{- end }}

{{/* The database: the chart's PostgreSQL's, or database's. */}}
{{- define "bomify-ui.database.host" -}}
{{- if .Values.postgresql.enabled }}
{{- include "bomify-ui.postgresql.fullname" . }}
{{- else }}
{{- required "database.host: name the PostgreSQL to keep the index in, or set postgresql.enabled" .Values.database.host }}
{{- end }}
{{- end }}

{{- define "bomify-ui.database.port" -}}
{{- if .Values.postgresql.enabled }}5432{{ else }}{{ .Values.database.port }}{{ end }}
{{- end }}

{{- define "bomify-ui.database.sslMode" -}}
{{- if .Values.postgresql.enabled }}disable{{ else }}{{ .Values.database.sslMode }}{{ end }}
{{- end }}

{{/* The Secret holding the database user's password, and its key. */}}
{{- define "bomify-ui.database.secretName" -}}
{{- if .Values.postgresql.enabled }}
{{- include "bomify-ui.postgresql.fullname" . }}
{{- else }}
{{- required "database.existingSecret: name the Secret holding the database user's password" .Values.database.existingSecret }}
{{- end }}
{{- end }}

{{- define "bomify-ui.database.secretKey" -}}
{{- if .Values.postgresql.enabled }}password{{ else }}{{ .Values.database.passwordKey }}{{ end }}
{{- end }}

{{/* The Secret holding the notification token. */}}
{{- define "bomify-ui.hooks.secretName" -}}
{{- .Values.hooks.existingSecret | default (printf "%s-hooks" (include "bomify-ui.fullname" .)) }}
{{- end }}

{{/*
A generated secret: the one already in the release's Secret name at key,
so it's kept across upgrades, or else a new one.
*/}}
{{- define "bomify-ui.generatedSecret" -}}
{{- $existing := lookup "v1" "Secret" .context.Release.Namespace .name }}
{{- if and $existing (hasKey $existing.data .key) }}
{{- index $existing.data .key }}
{{- else }}
{{- randAlphaNum 32 | b64enc }}
{{- end }}
{{- end }}
