# SPDX-FileCopyrightText: 2024-2026 Tim Hawes <me@timhawes.com>
#
# SPDX-License-Identifier: CC0-1.0

FROM python:3.15
COPY --from=ghcr.io/astral-sh/uv:0.13.12 /uv /uvx /bin/

ENV UV_PYTHON_DOWNLOADS=never

COPY . /app
WORKDIR /app
RUN uv sync --locked
ENV PATH="/app/.venv/bin:$PATH"

ENV DJANGO_SETTINGS_MODULE=hackdb.settings_docker

# Django 6.1+ "check" opens all databases, so provide a temporary database
# directory for the build-time checks and remove it in the same layer.
RUN useradd django \
    && mkdir -p /data/database \
    && python manage.py check \
    && python manage.py makemigrations \
    && rm -rf /data/database

COPY docker-entrypoint.sh /docker-entrypoint.sh

EXPOSE 8000
VOLUME [ "/data/config", "/data/database", "/data/static" ]
ENTRYPOINT ["/docker-entrypoint.sh"]
