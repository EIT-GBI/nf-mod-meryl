# nf-mod-meryl


Nextflow module for meryl. Used as a git submodule by pipelines.

Image: `ghcr.io/eit-gbi/nf-mod-meryl:latest`

## Processes

- `MERYL` — TODO: describe inputs/outputs

## Use as submodule
```bash
git submodule add https://github.com/eit-gbi/nf-mod-meryl.git modules/meryl
```

Then in your pipeline:
```
include { MERYL } from './modules/meryl/main.nf'
```
