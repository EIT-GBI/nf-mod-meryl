process MERYL_PRINT_GREATER_THAN_DISTINCT {
    tag "${meta.id}"

    input:
    tuple val(meta), path(database, arity: '1', stageAs: 'input.meryl')

    output:
    tuple val(meta), path("${meta.id}.repetitive_kmers.txt", glob: false), emit: repetitive_kmers

    script:
    def distinct = meta.getOrDefault('distinct', 0.9998).toString()
    if (!distinct.isBigDecimal() || distinct.toBigDecimal() < 0 || distinct.toBigDecimal() > 1) {
        error 'meta.distinct must be a fraction between 0 and 1'
    }

    def memory = task.memory ? "memory=${task.memory.toBytes() / 1073741824d}" : ''
    def prefix = meta.id.toString().replace("'", "'\"'\"'")
    """
    meryl print greater-than distinct=${distinct} threads=${task.cpus} ${memory} \\
        '${database}' > '${prefix}.repetitive_kmers.txt'
    """

    stub:
    def prefix = meta.id.toString().replace("'", "'\"'\"'")
    """
    touch -- '${prefix}.repetitive_kmers.txt'
    """
}
