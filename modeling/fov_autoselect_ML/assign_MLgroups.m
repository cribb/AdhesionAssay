function TableOut = assign_MLgroups(PlateTable)
% Prep-work for ML classification
    
    % The partitionRatio defines the "breakpoint" between datasets used for
    % training vs those used for validation. A partitionRatio of 0.8 sets
    % aside 80% of the known "good" images for training, while the remaning 
    % 20% are used for model validation.
    partitionRatio = 0.8; % 

    % Defining the data groups used for ML, where "train" data are used in 
    % training the model and "validate" are for validation.
    % Note: "test" group comes later, but prepping for it now
    ML_groupnames = categorical(["train", "validate", "test"]);

    % N = the number of experiments/plates
    N = height(PlateTable);
    
    % Assign IDs to datasets used in supervised learning ML. They should be
    % randomly but also reproducibly generated, so use constant seed value.
    rng(70165);
    PlateTable.ML_ID = transpose(randperm(N, N));
    rng("shuffle"); % reshuffle after 
    
    % ML IDs below the threshold are selected for training, and those above 
    % the threshold are selected for validation.
    thresh = floor(partitionRatio * N);    
    PlateTable.MLgrp(PlateTable.ML_ID <= thresh) = ML_groupnames(1);
    PlateTable.MLgrp(PlateTable.ML_ID >  thresh) = ML_groupnames(2);
    
    TableOut = PlateTable;

