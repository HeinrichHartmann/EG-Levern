# Homepage eg-levern.de

Hugo site, served from S3 + CloudFront.

## Dependencies

- hugo https://gohugo.io/ (`nix develop` provides the version used in CI)
- make https://www.gnu.org/software/make/

## Build

    make build

## Local Test Server

    make serve

## Deploy

Deployment is done by GitHub Actions (`.github/workflows/deploy.yml`), using
OIDC. There are no AWS credentials in this repository or on your machine.

- **Pull request** → preview on https://dev.eg-levern.de/ (noindex). There is
  one shared preview: the last PR that pushed wins. Fork PRs cannot deploy.
- **Merge / push to `master`** → production, https://eg-levern.de/.
  Production is additive: files removed from the repo stay in the bucket, so
  old links (PDFs, images) keep working.

Hosting (buckets, CloudFront, DNS, IAM roles) is owned by Cloud Admin in the
`box/infrastructure` repo. `infra/` in this repo is frozen and will be removed.
