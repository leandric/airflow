# Makefile para gerenciamento do Apache Airflow com Docker

IMAGE_NAME=atusmagna/apache-airflow
TAG=latest

.PHONY: build push up all

export AIRFLOW_HOME := $(HOME)/Documents/airflow

airflow-standalone:
	airflow standalone

# Constrói a imagem Docker
build:
	docker build -t $(IMAGE_NAME):$(TAG) .

# Faz o push da imagem para o Docker Hub
push: build
	docker push $(IMAGE_NAME):$(TAG)

# Sobe os containers com docker-compose
up:
	docker compose up -d

down:
	docker compose down

# Executa tudo: build, push e up
all: push up

airflow-init:
	@if [ ! -d "venv" ]; then \
		echo "Criando ambiente virtual..."; \
		python3 -m venv venv; \
	fi
	@echo "Ativando ambiente virtual e configurando Airflow..."
	@mkdir -p dags data
	@. venv/bin/activate && \
	export AIRFLOW_HOME="$(CURDIR)" && \
	export AIRFLOW__CORE__LOAD_EXAMPLES=False && \
	AIRFLOW_VERSION=3.0.2 && \
	PYTHON_VERSION="$$(python -c 'import sys; print(f"{sys.version_info.major}.{sys.version_info.minor}")')" && \
	CONSTRAINT_URL="https://raw.githubusercontent.com/apache/airflow/constraints-$${AIRFLOW_VERSION}/constraints-$${PYTHON_VERSION}.txt" && \
	pip install "apache-airflow==$${AIRFLOW_VERSION}" --constraint "$${CONSTRAINT_URL}" && \
	if [ -f requirements.txt ]; then \
		echo "Instalando dependências do requirements.txt..."; \
		pip install -r requirements.txt; \
	fi