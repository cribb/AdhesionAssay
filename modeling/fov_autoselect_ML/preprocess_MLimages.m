function imout = preprocess_MLimages(image)

targetsizeRC = [224 224];

im = im2single(image);
% im = rescale(im);
im = scale_imagesize_for_ML(im, targetsizeRC);
imout = repmat(im,1,1,3);

end


function imout = scale_imagesize_for_ML(im, targetsizeRC)

    imsize = size(im);
        
    scales = targetsizeRC ./ imsize;

    newsize = floor(min(scales) .* imsize);
    [new_height, new_width] = deal(newsize(1), newsize(2));

    im = imresize(im, newsize);
        
    padTop  = floor((targetsizeRC(1) - new_height)/2);
    padLeft = floor((targetsizeRC(2) - new_width)/2);

    % Create target size "stamp" of zeros. We'll overlay the scaled image on top.
    imout = zeros(targetsizeRC, 'like', im);
    imout(padTop + (1:new_height), padLeft + (1:new_width)) = im;

end