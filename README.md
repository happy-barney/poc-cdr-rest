
# How to run application

Application is provided as `docker compose` service.

At current stage there is only development environment configuration
available, production should have different configuration.

1. Build required images:
```
./bin/tt-dew build
```

2. Start development environment (it also installs CPAN dependencies)
```
./bin/tt-dew up
```

3. Start backend
```
./bin/tt-dew serve
```

You can tune port via `.env` file.

Run tests
```
./bin/tt-dew tests
```

Import csv file (runs in local environment):
```
bin/import/csv-file http://0:3003/ techtest_cdr_dataset.csv
```

# Technology choices

## Persistent storage - DuckDB

I've chosen to use this tech test as an opportunity to learn and practice `duckdb`.

It is columnar database. Columnar databases are better suited for data like CDR,
where is high expectation of repeating values to appear in one column.

There is something in `DBD::DuckDB` module causing "undefined function" warnings
in cleanup stage. I didn't find reason yet.

Architecture uses (from pure OOP point of view) abstract classes `Model`
and `Model::SQL`, which imports almost everyting except of connect and import process.

## Web application framework - Dancer2

I just love DSL and Dancer2 delivers.

## Testing framework - Test::YAFT

This is testing framework developed my myself which should focus on explaining
how code "should" work.

## Environment - docker compose

I'm using containers to separate my environment from project requirements,
useful especially when using services which requires system resource, for
example databases or bunch of backend services.

Typical backend application consists of:
- `app` service
- `db` service
- `auth` user authentication service
- `proxy` nginx before application

That requires lot of ports which in docker compose environment I can hide
into sub-network.

Approach also allows me to use `git worktree` and have dedicated environment
for each branch.

# Assumptions

## Call date/time info

I assumed that `call_date` represents date when call ended.
If it represents date when call started, additional logic detecting
whether `end_time` < `duration` will be needed.

# Future enhancements

Should this be project running beyond this mvp ...

## Upload

REST service supports only synchronous upload of CSV data.

Support for CSV files or CSV in ZIP (like one from assignment) is implemented
and tested but not used.

I'd like to look at direct upload mechanisms, for example DAV.

Upload should be handled asynchronously (for example: rabbitmq).

Upload should also specify CDR data format, via configurable CSV::Reader transformation,
most likely excluding transformation into dedicated classes.

## Data size and retention

This application stores all data in single parquet file.

Should I use this in production, I'd at least split uploads into files by month
at least for better retention.

## Better data validation

I did some data validation using mostly by `Type::Tiny` constraints
but not every data is validated, only those which are used by application.

Those not are just passed through (for example it doesn't enforce `reference` to be unique)

## Minor improvements

- query be recipient as well
- use exception classes instead of data structure

# Implementation notes

## Naming

Naming isn't my strongest suit, I usually require quite a time to come out
with good names.

## PostgreSQL variant

Current application allows easy transformation to use PostgreSQL.
In fact only new `Model::Pg` implemening few steps is needed:
- setup schema (especially indexes)
- setup connect
- setup import (I'd use `COPY` from stdin into table)
- import record (`pg_putline`)
- finish import

## Authentication

REST service itself is not authenticated assuming authentication will
done higher layers of deployment, for example by `nginx`.

Same for SSL support.

# API documentation

I'd use modularized OpenAPI, for exmaple:

main.yaml
```
paths:
  /api/v1/cdr/:caller_id:
    get:
      $ref: './operations/operation-show-cdr.yaml'
  /api/v1/cdr/:caller_id/expensive:
    get:
      $ref: './operations/operation-show-expensive-cdr.yaml'
```
