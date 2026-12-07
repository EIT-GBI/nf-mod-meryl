# nf-mod-meryl

Nextflow module for counting k-mers and exporting the high-frequency k-mers used by Winnowmap. The container builds Meryl 1.4.2 from a pinned, checksummed source release on Debian 13. [Meryl source](https://github.com/marbl/meryl)

Image `ghcr.io/eit-gbi/nf-mod-meryl:latest`

## Inputs and outputs

| Channel | Tuple | Description |
| --- | --- | --- |
| Input `sequences` | `tuple val(meta), path(sequence)` | Metadata and one FASTA or FASTQ file, optionally gzip-compressed |
| Output `database` | `tuple val(meta), path(database)` | Full Meryl count database in the `<id>.meryl` directory |
| Output `repetitive_kmers` | `tuple val(meta), path(repetitive_kmers)` | Headerless text file `<id>.repetitive_kmers.txt` with a k-mer and its count on each line |

Set `meta.id` to the output basename. `meta.kmer_size` accepts integers from `3` to `64` and defaults to `15`. `meta.distinct` sets the fraction of distinct k-mers for Meryl’s `greater-than distinct=` filter and defaults to `0.9998`. To prepare a Winnowmap reference, count the reference FASTA once and pass the filtered list with that same FASTA. Keep the k-mer size consistent with the Winnowmap preset or its `-k` override. [Winnowmap reference preparation](https://github.com/marbl/Winnowmap#usage)

## Use in a pipeline

```bash
git submodule add https://github.com/eit-gbi/nf-mod-meryl.git modules/meryl
```

Add this to your pipeline’s `nextflow.config` and enable your container runtime profile.

```groovy
includeConfig 'modules/meryl/conf/module.config'
```

```groovy
include { MERYL } from './modules/meryl/main.nf'

workflow {
    sequences = channel.of(
        tuple([id: 'reference'], file('reference.fa', checkIfExists: true))
    )

    MERYL(sequences)
    MERYL.out.database.view()
    MERYL.out.repetitive_kmers.view()
}
```

You can also import `MERYL_MERYL` from `./modules/meryl/meryl/main.nf` to call the process directly. Use a `withName: MERYL_MERYL` selector to configure `cpus`, `memory`, or additional `meryl count` options through `ext.args`. The calling pipeline controls output publishing.

To use a local image, run `docker build -t nf-mod-meryl:local modules/meryl` from the pipeline root and add this override after `includeConfig`.

```groovy
process {
    withName: MERYL_MERYL {
        container = 'nf-mod-meryl:local'
    }
}
```
