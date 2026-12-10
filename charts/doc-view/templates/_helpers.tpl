{{/*
Expand the name of the chart.
*/}}
{{- define "doc-view.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "doc-view.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "doc-view.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "doc-view.labels" -}}
helm.sh/chart: {{ include "doc-view.chart" . }}
{{ include "doc-view.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "doc-view.selectorLabels" -}}
app.kubernetes.io/name: {{ include "doc-view.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Create the name of the service account to use
*/}}
{{- define "doc-view.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "doc-view.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{/*
Hostnamen für DOC_VIEW_ALLOWED_HOSTS: Service-Namen im Cluster, Ingress-Hosts und allowedHosts.
localhost und 127.0.0.1 erlaubt doc-view ohnehin.
*/}}
{{- define "doc-view.allowedHosts" -}}
{{- $svc := include "doc-view.fullname" . -}}
{{- $ns := .Release.Namespace -}}
{{- $hosts := list $svc (printf "%s.%s" $svc $ns) (printf "%s.%s.svc" $svc $ns) (printf "%s.%s.svc.cluster.local" $svc $ns) -}}
{{- if .Values.ingress.enabled -}}
{{- range .Values.ingress.hosts -}}
{{- $hosts = append $hosts .host -}}
{{- end -}}
{{- end -}}
{{- $hosts = concat $hosts .Values.allowedHosts -}}
{{- join "," (uniq $hosts) -}}
{{- end }}

{{/*
Öffentliche Adresse der App (DOC_VIEW_PUBLIC_URL): publicUrl oder der erste Ingress-Host.
*/}}
{{- define "doc-view.publicUrl" -}}
{{- if .Values.publicUrl -}}
{{- trimSuffix "/" .Values.publicUrl -}}
{{- else if and .Values.ingress.enabled .Values.ingress.hosts -}}
{{- printf "%s://%s" (ternary "https" "http" (not (empty .Values.ingress.tls))) (first .Values.ingress.hosts).host -}}
{{- end -}}
{{- end }}

{{/*
Bricht die Installation mit einer verständlichen Meldung ab, wenn Werte für Keycloak fehlen.
*/}}
{{- define "doc-view.validateValues" -}}
{{- if .Values.keycloak.enabled -}}
{{- if not .Values.keycloak.issuerUrl -}}
{{- fail "keycloak.issuerUrl fehlt (z. B. https://keycloak.example.ch/realms/team)." -}}
{{- end -}}
{{- if not .Values.keycloak.clientId -}}
{{- fail "keycloak.clientId fehlt." -}}
{{- end -}}
{{- if not (include "doc-view.publicUrl" .) -}}
{{- fail "Für Keycloak braucht doc-view seine öffentliche Adresse: publicUrl setzen oder den Ingress aktivieren." -}}
{{- end -}}
{{- end -}}
{{- end }}
