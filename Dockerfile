FROM apache/airflow:3.0.2 AS base

# root para mexer em /etc
USER root
RUN apt-get update && apt-get install -y --no-install-recommends tzdata && \
    ln -snf /usr/share/zoneinfo/America/Sao_Paulo /etc/localtime && \
    echo "America/Sao_Paulo" > /etc/timezone && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

# usuário airflow
USER airflow

# Ajustes da sua aplicação
ENV TZ=America/Sao_Paulo
COPY --chown=airflow:root ./dags /opt/airflow/dags
COPY --chown=airflow:root ./conf /opt/airflow/conf
COPY --chown=airflow:root ./data /opt/airflow/data
COPY --chown=airflow:root ./config /opt/airflow/config
COPY ./requirements.txt /

# A imagem já vem com o Airflow 3.0.2; não precisa reinstalar o próprio airflow
RUN pip install --no-cache-dir -r /requirements.txt