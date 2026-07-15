function sout = find_particles(im, radius_minmax, keepimages)
    
    [centers, radii] = imfindcircles(im, radius_minmax);
    
    if ~keepimages
        im = [];
    end

    sout = table({im}, {centers}, {radii});
    sout.Properties.VariableNames = {'Image', 'Centers', 'Radii'};
    sout.Properties.VariableUnits = {'[px]',  '[px]',    '[px]'};
end
