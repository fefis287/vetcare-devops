{{/* Nome base de todos os recursos: o nome da release (ex.: vetcare-dev) */}}
{{- define "vetcare.nome" -}}
{{- .Release.Name | trunc 50 | trimSuffix "-" -}}
{{- end -}}

{{/* Etiquetas comuns, usadas para filtrar recursos com kubectl -l */}}
{{- define "vetcare.etiquetas" -}}
app.kubernetes.io/name: vetcare
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/version: {{ .Values.imagem.etiqueta | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
vetcare/ambiente: {{ .Values.ambiente }}
{{- end -}}

{{- define "vetcare.seletorApp" -}}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/component: aplicacao
{{- end -}}

{{- define "vetcare.seletorBanco" -}}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/component: banco
{{- end -}}

{{/* Variáveis de ambiente usadas pela aplicação e pelo Job de seed */}}
{{- define "vetcare.variaveis" -}}
- name: VETCARE_AMBIENTE
  value: {{ .Values.ambiente | quote }}
- name: VETCARE_VERSAO
  value: {{ .Values.imagem.etiqueta | quote }}
- name: DB_SENHA
  valueFrom:
    secretKeyRef:
      name: {{ include "vetcare.nome" . }}-segredos
      key: senha-banco
- name: DATABASE_URL
  value: "postgresql+psycopg://{{ .Values.banco.usuario }}:$(DB_SENHA)@{{ include "vetcare.nome" . }}-banco:5432/{{ .Values.banco.nome }}"
- name: VETCARE_SECRET
  valueFrom:
    secretKeyRef:
      name: {{ include "vetcare.nome" . }}-segredos
      key: chave-sessao
{{- end -}}
