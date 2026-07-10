function Fid  = ba_makeFid(k, rngseed)
% BA_MAKEFID generates unique File IDs for an adhesion assay run.
%

    bitwidth = 50;

    if nargin < 2 || isempty(rngseed)
        rng('shuffle');
    else
        rng(rngseed);
    end

    if nargin < 1 || isempty(k)
        k = 1;
    end

    Fid(:,1) = randperm(2^bitwidth,k);

