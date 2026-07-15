% runme
keepImagesTF = true;

% ONLY NEED TO RUN THE FRAME/ZIPFILE EXTRACTION ONCE 
% extract_firstframes_from_zips;


RawData = prep_rawdata(keepImagesTF);
RawData.ParticleTable = add_particlestats(RawData.ParticleTable);
RawData.PlateTable = assign_MLgroups(RawData.PlateTable);

plot_countvsdist(RawData.ParticleTable);
plot_suitability(RawData.ParticleTable);
plot_topbottom_images(RawData);


[MLtrain, MLvalidate, suitmu, suitsigma] = prepMLinputs(RawData);

% create Datastores and tranform data for ML

% TRAINING datastore
imDS = arrayDatastore(MLtrain.Image, "OutputType","same");
imDS = transform(imDS, @(x){ preprocess_MLimages(x{1}) });

scoreDS = arrayDatastore(MLtrain.TargetScore, "OutputType","same");
scoreDS = transform(scoreDS, @(y) {y});

trainDS = combine(imDS, scoreDS);

sample = read(trainDS);

% VALIDATION datastores

% % Image datastore
valImDS = arrayDatastore(MLvalidate.Image, "OutputType","same");
valImDS = transform(valImDS, @(x){ preprocess_MLimages(x{1}) });

% % Suitability datastore
valScoreDS = arrayDatastore(MLvalidate.TargetScore, "OutputType","same");
valScoreDS = transform(valScoreDS, @(y) {y});

% % Correlate/combine the two
valDS = combine(valImDS, valScoreDS);

% % manually check datatypes
sample = read(valDS);

% spinupML model
net = resnet18;

% replace the head (5 layers deep) with suitability optimization
net.Layers(end-5:end)
lgraph = layerGraph(net);
lgraph = removeLayers(lgraph, ["fc1000","prob","ClassificationLayer_predictions"]);
newHead = fullyConnectedLayer(1, "Name", "fc_suitability", "WeightLearnRateFactor", 10, "BiasLearnRateFactor", 10);
lgraph = addLayers(lgraph, newHead);
lgraph = connectLayers(lgraph, "pool5", "fc_suitability");
netRegression = dlnetwork(lgraph);
analyzeNetwork(netRegression);


layerNames = string({netRegression.Layers.Name});

for k = 1:numel(layerNames)
    if layerNames(k) ~= "fc_suitability"
        try
            netRegression = setLearnRateFactor( ...
                netRegression, layerNames(k), "Weights", 0);
        catch
        end

        try
            netRegression = setLearnRateFactor( ...
                netRegression, layerNames(k), "Bias", 0);
        catch
        end
    end
end

options = trainingOptions("adam", ...
    MaxEpochs = 10, ...
    MiniBatchSize = 16, ...
    InitialLearnRate = 1e-4, ...
    Shuffle = "every-epoch", ...
    ValidationData = valDS, ...
    ValidationFrequency = 10, ...
    Plots = "training-progress", ...
    Verbose = true);

% Build optimized model with new head (takes a long time)
netRegression = trainnet(trainDS, netRegression, "mse", options);

predTarget = minibatchpredict(netRegression, valDS);
predScore = predTarget * suitsigma + suitmu;
trueScore = MLvalidate.SuitabilityScore;

figure; 
plot(trueScore, predScore, '.'); 
xlabel('TrueScore'); 
ylabel('PredictedScore'); 
xlim([0 max(trueScore)]); 
ylim([0 max(predScore)]);

residual = predScore - trueScore;
absResidual = abs(residual);
[~,idx] = sort(absResidual,"descend");
Worst9 = MLvalidate(idx(1:9),:);

figure;
montage(Worst9.Image, "BorderSize", [2 2], "BackgroundColor", [0.2 0.2 0.2]);
title("Worst 9, by residual");