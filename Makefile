# Local development only. Deployment is done by GitHub Actions
# (.github/workflows/deploy.yml): merge to master -> eg-levern.de,
# pull request -> dev.eg-levern.de. There are no AWS credentials here.

.PHONY: serve
serve:
	hugo server -D --port 1314 --bind 0.0.0.0 --

.PHONY: build
build:
	hugo --cleanDestinationDir
