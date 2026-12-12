# EG-Levern Project Documentation

## Overview
EG-Levern is a Hugo-based static website for a German energy cooperative (Energiegenossenschaft Levern). The site provides information about the cooperative, electricity market data, legal documents, and member services.

## Technology Stack
- **Static Site Generator**: Hugo (https://gohugo.io/)
- **Build Tool**: Make
- **Deployment**: AWS S3 + CloudFront CDN
- **Development Environment**: Nix flake
- **Content Format**: Markdown with YAML frontmatter

## Project Structure
```
/
├── config.yaml          # Hugo site configuration
├── content/             # Markdown content files
│   ├── _index.md        # Homepage content
│   ├── datenschutz.md   # Privacy policy (German)
│   ├── impressum.md     # Legal notice (German)
│   ├── satzung.md       # Bylaws/statute (German)
│   ├── jubilaeum.md     # Anniversary content
│   ├── Kontaktdatenblatt.md # Contact data sheet
│   ├── Marktdaten.md    # Market data
│   └── strom/           # Electricity-related content
│       ├── _index.md    # Electricity section index
│       └── 2024.md      # 2024 electricity data
├── layouts/             # Hugo templates
│   ├── _default/        # Default page layouts
│   ├── partials/        # Reusable template components
│   └── shortcodes/      # Custom Hugo shortcodes
├── static/              # Static assets (not processed by Hugo)
│   ├── images/          # Image files
│   ├── pdf/             # PDF documents
│   ├── styles/          # CSS stylesheets
│   ├── cert/            # Certificate files
│   └── desktopdefault.aspx/ # Legacy ASP.NET files
├── archetypes/          # Content templates for new pages
├── .github/
│   ├── workflows/deploy.yml  # OIDC deploy: master -> prod, PR -> dev
│   └── dev-robots.txt        # Dev-only robots.txt (Disallow: /)
├── infra/               # FROZEN legacy OpenTofu, to be deleted
└── Makefile            # Local dev only: serve, build
```

## Key Commands

### Development
```bash
make serve              # Start Hugo dev server on http://localhost:1314
```

### Build
```bash
make build             # Build static site to ./public/
```

### Deploy
No local deploy. Open a PR to preview on dev.eg-levern.de; merge to `master`
to publish to production (after human approval).

### Hugo Commands
```bash
hugo server -D --port 1314 --bind 0.0.0.0  # Development server
hugo                                        # Build static site
```

## Configuration
- **Hugo Config**: `config.yaml`
  - Site title: "EG Levern"
  - Goldmark renderer with table extensions
  - Unsafe HTML rendering enabled

## Content Management
- All content is in German
- Uses Hugo's content organization with sections
- Markdown files with YAML frontmatter
- Static assets served from `/static/` directory

## Deployment Details

Hosting is a Hugo build served from S3 + CloudFront. It is owned by Cloud
Admin in the owner's `box/infrastructure` repo (`eg_levern_de.tf`, module
`modules/static-site`), not by this repo. **Deploys happen only through
GitHub Actions (OIDC)** — `.github/workflows/deploy.yml`. There are no AWS
keys in the repo, in GitHub secrets, or on developer machines, and no
`make deploy`.

| | Production | Dev / review |
|---|---|---|
| Trigger | push/merge to `master` | any pull request |
| URL | https://eg-levern.de (+ `www.`) | https://dev.eg-levern.de (noindex) |
| Bucket | `s3://eg-levern.de` | `s3://dev.eg-levern.de` |
| Distribution | `E10ZTYJ5ECJ0E4` | `E3IVPSRC5CMIRP` |
| IAM role (OIDC) | `eg-levern-de-deploy` | `dev-eg-levern-de-deploy` |
| Sync | additive (never deletes) | `--delete` (mirrors the PR) |

- **Production is the live site, real customers.** Merging to `master`
  deploys it, so get explicit human approval for the specific change first.
  Never push directly to `master`; use a feature branch and PR.
- **Dev is one shared preview**: the last PR that pushed wins. Fork PRs get no
  OIDC token and cannot deploy.
- Dev is kept out of search engines by an `X-Robots-Tag` header plus
  `.github/dev-robots.txt`, copied to `robots.txt` at build time.
  Production has no `robots.txt`.
- Production never deletes from the bucket on purpose: old PDFs and images
  must keep working for old links. Removing a file from the repo does not
  remove it from prod.
- DNS, buckets, CloudFront and IAM: request changes from Cloud Admin through
  a task; do not self-serve.
- `infra/` (old OpenTofu) is **frozen**: do not run `tofu plan/apply` there.
  It will be deleted once Cloud Admin confirms the old distributions are gone.

## Infrastructure as Code
Infrastructure now lives in the owner's `box/infrastructure` repo and is
owned by Cloud Admin. The OpenTofu in `infra/` and `infra/iam/` is frozen
legacy: do not run `tofu` there and do not touch the production distribution
or certificates. See `infra/README.md` for history.

## Development Environment
- Uses Nix flake for reproducible development environment
- Hugo and Make are the primary dependencies
- `.envrc` file for direnv integration

## Content Types
- **Homepage**: Main landing page (`_index.md`)
- **Legal Pages**: Privacy policy, legal notice, bylaws
- **Energy Data**: Electricity market information and annual reports
- **Corporate**: Contact information, anniversary content
- **Static Resources**: PDFs, images, certificates

## Notes
- This is a content-focused site with minimal interactivity
- All content appears to be in German
- Legacy ASP.NET files present in static directory (possibly for compatibility)
- Site uses Hugo's default URL structure and routing