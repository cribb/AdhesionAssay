function plot_topbottom_images(RawData)

    DataTable = innerjoin(RawData.FileTable, ...
                          RawData.ParticleTable(:,{'Fid', 'BeadCount', 'MedianDist', 'SuitabilityScore', 'SuitabilityBin'}));
    
    % High performers (90% percentile)
    HighTable = DataTable( DataTable.SuitabilityBin == 10, :);
    HighTable = innerjoin(HighTable, RawData.ImageTable, "Keys", "Fid");
    
    % Low performers (10% percentile)
    LowTable = DataTable( DataTable.SuitabilityBin ==  1, :);
    LowTable = innerjoin(LowTable, RawData.ImageTable, "Keys", "Fid");
        
    figure; 
    montage(HighTable.Image, "BorderSize", [2 2], "BackgroundColor", [0.2 0.2 0.2]);
    title("Top 10%");
    
    figure;
    montage(LowTable.Image, "BorderSize", [2 2], "BackgroundColor", [0.2 0.2 0.2]);
    title("Bottom 10%");

