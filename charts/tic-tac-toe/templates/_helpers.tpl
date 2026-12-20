{{/* Имя ресурсов: имя релиза, например "ttt". */}}
{{- define "ttt.fullname" -}}
{{- .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/* Метки, по которым Service и Deployment находят поды. Не меняются. */}}
{{- define "ttt.selectorLabels" -}}
app.kubernetes.io/name: {{ .Chart.Name }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end -}}

{{/* Все метки: селектор + служебные. */}}
{{- define "ttt.labels" -}}
{{ include "ttt.selectorLabels" . }}
app.kubernetes.io/version: {{ include "ttt.tag" . | trunc 63 | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version }}
{{- end -}}

{{- define "ttt.tag" -}}
{{- .Values.image.tag | default .Chart.AppVersion -}}
{{- end -}}
