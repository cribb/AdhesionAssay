function outs = plot_suitability(ParticleTable)

    suitscore = repelem(ParticleTable.SuitabilityScore, ...);
                cellfun(@numel, ParticleTable.NearestNeighborDists));


    fig = figure;
    histogram(suitscore)
    xlabel('Suitability Score (Ndist * BeadCount)')

    outs = 0;

    