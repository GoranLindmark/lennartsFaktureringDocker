FROM rocker/r-ver:4.3.1

## ---- system dependencies ----
RUN apt-get update && apt-get install -y \
    build-essential \
    libuv1-dev \
    zlib1g-dev \
    ca-certificates \
    curl \
    pandoc \
    libcurl4-openssl-dev \
    libssl-dev \
    libxml2-dev \
    libsqlite3-dev \
    libfontconfig1 \
    libxt-dev \
    libx11-dev \
    && update-ca-certificates \
    && rm -rf /var/lib/apt/lists/*

ENV R_DOWNLOAD_FILE_METHOD=curl

## ---- install R packages ----
RUN R -e "options(repos='https://cloud.r-project.org'); install.packages(c( \
    'shiny','DT','shinydashboard','DBI','RSQLite', \
    'dplyr','purrr','magrittr','stringr', \
    'rmarkdown','readxl','lubridate', \
    'shinyjs','promises','future','zip','dbplyr', \
    'tinytex' \
))"

## ---- create runtime user ----
RUN useradd -ms /bin/bash ruser

## ---- copy app ----
WORKDIR /home/ruser/sandbox/shiny/radeologyFlow
COPY . .

## ---- fix permissions ----
RUN chown -R ruser:ruser /home/ruser

## ---- switch to ruser ----
USER ruser
WORKDIR /home/ruser/sandbox/shiny/radeologyFlow

## ---- TinyTeX ----
RUN R -e "tinytex::install_tinytex()"
RUN /home/ruser/.TinyTeX/bin/*/tlmgr install fancyhdr makecell changepage titling

EXPOSE 3838
CMD ["R", "-e", "shiny::runApp('.', host='0.0.0.0', port=3838)"]