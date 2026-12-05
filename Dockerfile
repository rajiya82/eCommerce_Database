
FROM postgres:16-alpine

ENV POSTGRES_DB=ecommerce_dw \
    POSTGRES_USER=postgres

COPY initdb/*.sql /docker-entrypoint-initdb.d/

EXPOSE 5432