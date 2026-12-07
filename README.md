# nf-mod-meryl

Nextflow module for counting k-mers and exporting the high-frequency k-mers used by Winnowmap. The container builds Meryl 1.4.2 from a pinned, checksummed source release on Debian 13. [Meryl source](https://github.com/marbl/meryl)

Image `ghcr.io/eit-gbi/nf-mod-meryl:latest`

## Processes

| Process | Path | Input | Emits |
| --- | --- | --- | --- |
| `MERYL_COUNT` | `count/main.nf` | `tuple val(meta), path(sequence)` with one FASTA or FASTQ file, optionally gzip-compressed | `database` with `tuple val(meta), path(database)` for the `<id>.meryl` directory |
| `MERYL_PRINT_GREATER_THAN_DISTINCT` | `print_greater_than_distinct/main.nf` | `tuple val(meta), path(database)` with any compatible Meryl database directory | `repetitive_kmers` with `tuple val(meta), path(repetitive_kmers)` for the headerless `<id>.repetitive_kmers.txt` list of k-mers and counts |

Set `meta.id` to the output basename. For counting, `meta.kmer_size` accepts integers from `3` to `64` and defaults to `15`. For filtering, `meta.distinct` accepts a fraction from `0` to `1` and defaults to `0.9998`.

## Use in a pipeline

```bash
git submodule add https://github.com/eit-gbi/nf-mod-meryl.git modules/meryl
```

Add this to your pipeline’s `nextflow.config` and enable your container runtime profile.

```groovy
includeConfig 'modules/meryl/conf/module.config'
```

Import either process directly. To prepare a Winnowmap reference, run both as shown below and pass the filtered list alongside the original reference FASTA. Keep the k-mer size consistent with the Winnowmap preset or its `-k` override. [Winnowmap reference preparation](https://github.com/marbl/Winnowmap#usage)

```groovy
include { MERYL_COUNT } from './modules/meryl/count/main.nf'
include { MERYL_PRINT_GREATER_THAN_DISTINCT } from './modules/meryl/print_greater_than_distinct/main.nf'

workflow {
    sequences = channel.of(
        tuple([id: 'reference'], file('reference.fa', checkIfExists: true))
    )

    MERYL_COUNT(sequences)
    MERYL_PRINT_GREATER_THAN_DISTINCT(MERYL_COUNT.out.database)
}
```

The root `main.nf` also exports a `MERYL` workflow that takes the sequence channel, runs both commands and emits `database` and `repetitive_kmers`. Use `withName: MERYL_COUNT` or `withName: MERYL_PRINT_GREATER_THAN_DISTINCT` to configure `cpus` and `memory` for each process. Set `ext.args` on `MERYL_COUNT` for extra counting options. The calling pipeline controls output publishing.

To use a local image, run `docker build -t nf-mod-meryl:local modules/meryl` from the pipeline root and add this override after `includeConfig`.

```groovy
process {
    withName: 'MERYL_.*' {
        container = 'nf-mod-meryl:local'
    }
}
```
