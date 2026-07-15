function outs = plot_countvsdist(ParticleTable)

    beadcount = repelem(ParticleTable.BeadCount, ...
                cellfun(@numel, ParticleTable.NearestNeighborDists));

    neardist = vertcat(ParticleTable.NearestNeighborDists{:});


    fig = figure; 
    plot(log10(beadcount), log10(neardist), '.');
    xlabel('log_{10}(Bead Count)');
    ylabel('log_{10}(Nearest Neighbor Distance)')


    outs = 0;