% Prep-work for ML classification


[g, PlateTable] = findgroups(FileTable(:,"PlateName"));
N = height(PlateTable);


% Assign ML groups for supervised learning, i.e.,);
rng(70165);
PlateTable.ML_ID = transpose(randperm(N, N));
rng("shuffle");
partitionRatio = 0.8; % 80% training, 20% validation (for known "good" images)
thresh = floor(partitionRatio * N);
ML_groupnames = categorical(["train", "validate", "teat"]);
PlateTable.MLgrp(PlateTable.ML_ID <= thresh) = ML_groupnames(1);
PlateTable.MLgrp(PlateTable.ML_ID >  thresh) = ML_groupnames(2);a
