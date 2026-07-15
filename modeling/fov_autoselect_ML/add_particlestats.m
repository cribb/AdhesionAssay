function ParticleTableOut = add_particlestats(ParticleTable)
% prep power-law suitability scores/data

T = ParticleTable;

T.BeadCount= cell2mat(cellfun(@numel,T.Radii,'UniformOutput',false));
T.NearestNeighborDists = cellfun(@nndist,T.Centers,'UniformOutput',false);
T.MeanDist = cell2mat(cellfun(@(x1)mean(x1,'omitnan'),T.NearestNeighborDists,'UniformOutput',false));
T.MinimumDist = cell2mat(cellfun(@(x1)min(x1,[],'omitnan'),T.NearestNeighborDists,'UniformOutput',false));
T.MedianDist = cell2mat(cellfun(@(x1)median(x1,'omitnan'),T.NearestNeighborDists,'UniformOutput',false));
T.MeanRadius = cell2mat(cellfun(@(x1)mean(x1,'omitnan'),T.Radii,'UniformOutput',false));
T.MinimumRadius = cell2mat(cellfun(@(x1)min(x1,[],'omitnan'),T.Radii,'UniformOutput',false));
T.MedianRadius = cell2mat(cellfun(@(x1)median(x1,'omitnan'),T.Radii,'UniformOutput',false));

% Simplest zeroth order heuristic for ranking FOV images: prefer images
% with more beads that are farther apart.
T.SuitabilityScore = T.MedianDist .* T.BeadCount;
T.SuitabilityBin = discretize(T.SuitabilityScore, 10);

ParticleTableOut = T;

