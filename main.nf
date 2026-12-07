include { MERYL_COUNT } from './count/main'
include { MERYL_PRINT_GREATER_THAN_DISTINCT } from './print_greater_than_distinct/main'

workflow MERYL {
    take:
    sequences

    main:
    MERYL_COUNT(sequences)
    MERYL_PRINT_GREATER_THAN_DISTINCT(MERYL_COUNT.out.database)

    emit:
    database = MERYL_COUNT.out.database
    repetitive_kmers = MERYL_PRINT_GREATER_THAN_DISTINCT.out.repetitive_kmers
}
