process MERYL_COUNT {
    tag "${meta.id}"

    input:
    tuple val(meta), path(sequence, arity: '1', stageAs: 'input/*')

    output:
    tuple val(meta), path("${meta.id}.meryl", glob: false), emit: database

    script:
    def kmerSize = meta.getOrDefault('kmer_size', 15).toString()
    if (!kmerSize.isInteger() || !(kmerSize.toInteger() in 3..64)) {
        error 'meta.kmer_size must be an integer between 3 and 64'
    }
    def args = task.ext.args ?: ''
    def memory = task.memory ? "memory=${task.memory.toBytes() / 1073741824d}" : ''
    def prefix = meta.id.toString().replace("'", "'\"'\"'")
    def stagedSequence = sequence.toString().replace("'", "'\"'\"'")
    def merylInput = sequence.name.toLowerCase().endsWith('.gz') ? 'sequence.gz' : 'sequence'
    """
    set -euo pipefail

    # Meryl passes compressed paths through a shell, so give it a fixed filename.
    ln -s -- '${stagedSequence}' '${merylInput}'

    meryl count k=${kmerSize} threads=${task.cpus} ${memory} ${args} \\
        output './${prefix}.meryl' '${merylInput}'
    """

    stub:
    def prefix = meta.id.toString().replace("'", "'\"'\"'")
    """
    mkdir -- '${prefix}.meryl'
    """
}
