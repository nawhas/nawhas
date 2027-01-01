{{- define "nawhas.labels" -}}
app.kubernetes.io/name: {{ .Chart.Name }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end -}}

{{- define "nawhas.componentLabels" -}}
{{ include "nawhas.labels" .context }}
app: {{ .component }}
app.kubernetes.io/component: {{ .component }}
{{- end -}}
