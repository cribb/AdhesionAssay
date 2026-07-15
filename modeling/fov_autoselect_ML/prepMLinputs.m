function [MLtrain, MLvalidate, suitmu, suitsigma] = prepMLinputs(RawData)

    MLinputdata = innerjoin(RawData.ImageTable, RawData.ParticleTable(:,{'Fid', 'SuitabilityScore'}));
    MLinputdata = innerjoin(MLinputdata, RawData.FileTable(:,{'Fid','PlateName'}));
    MLinputdata = innerjoin(MLinputdata, RawData.PlateTable(:,{'PlateName','MLgrp'}));

    MLinputdata = movevars(MLinputdata, {'PlateName', 'MLgrp', 'Image', 'SuitabilityScore'}, 'After', 'Fid');

    % MLvalidate = MLinputdata(:, MLinputdata.MLgrp == "validate");
    MLtrain = MLinputdata(MLinputdata.MLgrp == "train", :);
    [MLtrain.TargetScore, suitmu, suitsigma] = scale(MLtrain.SuitabilityScore);

    MLvalidate = MLinputdata(MLinputdata.MLgrp == "validate", :);
    MLvalidate.TargetScore = (MLvalidate.SuitabilityScore - suitmu)/suitsigma;
    pause(0.01);
    
    % outs.MLtrain = MLtrain;
    % outs.MLvalidate = MLvalidate;
    % outs.SuitabilityCenter = suitmu;
    % outs.SuitabilityScale  = suitsigma;


% center and scale for SuitabilityScore
function [y, mu, sigma] = scale(x)
     mu = mean(x);
     sigma = std(x);
     y = (x - mu) / sigma;

function x = unscale(y, mu, sigma)
    x = y * sigma + mu;