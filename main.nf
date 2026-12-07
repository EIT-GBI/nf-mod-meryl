include { MERYL_MERYL } from './meryl/main'

workflow MERYL {
    take:
    sequences

    main:
    MERYL_MERYL(sequences)

    emit:
    database = MERYL_MERYL.out.database
    repetitive_kmers = MERYL_MERYL.out.repetitive_kmers
}
