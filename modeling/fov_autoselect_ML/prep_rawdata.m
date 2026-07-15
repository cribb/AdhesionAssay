function outs = prep_rawdata(keepImagesTF)
    rootpath = 'C:\Users\cribb\Desktop\data_autofind\';
    datapath= [rootpath, '\firstframes'];
    radius_minmax = [8 30];
    
    if nargin < 1 || isempty(keepImagesTF)
        keepImagesTF = false;
    end
    
    cd(datapath)
    filelist = dir('**/*.pgm');
    
    FileTable = mk_file_table(filelist);
    
    % The experiments (collections of well files) come from the paths. We want 
    % to split the ML datasets along Experiments (Plates), so assign the plates
    % IDs (ExperimentID, SlideID, same difference)
    [~, PlateTable] = findgroups(FileTable(:,"PlateName"));
    N = height(PlateTable);
    PlateTable.PlateID = (1:N)';
    
    % Here, as a design choice, loading the images is coupled with finding 
    % the particles to avoid storing all images (unless we want to)
    [g, ParticleTable] = findgroups(FileTable(:,"Fid"));
    T = splitapply(@(x1,x2)sa_FindParticles(x1,x2,radius_minmax,keepImagesTF), ...
                              FileTable.Path, FileTable.Filename, ...
                              g);
    ParticleTable = horzcat(ParticleTable, T(:,{'Centers','Radii'}));
    ImageTable = table(ParticleTable.Fid, T.Image, 'VariableNames', {'Fid','Image'});
    
    outs.PlateTable = PlateTable;
    outs.FileTable = FileTable;
    outs.ParticleTable = ParticleTable;
    if keepImagesTF
        outs.ImageTable = ImageTable;
    end
end


function Tout = mk_file_table(filelist)
    Tout = struct2table(filelist);    
    Tout.Fid = ba_makeFid(height(Tout));

    Tout = renamevars(Tout, ["folder", "name"], ["Path", "Filename"]);

    Tout.Path = string(Tout.Path);    
    Tout.Filename = string(Tout.Filename);
    Tout.PlateName = cellfun(@pathtail,Tout.Path,"UniformOutput",false);

    Tout = removevars(Tout, ["isdir", "bytes", "date", "datenum"]);
    Tout = movevars(Tout, ["PlateName", "Path", "Filename"], "after", "Fid");

end


function sout = sa_FindParticles(path, filename, radius_minmax, keepimages)
    im = imread(fullfile(path, filename));
    sout = find_particles(im, radius_minmax, keepimages);
end


% helper function(s)

function tail = pathtail(directory, sep, tail_length)
% This is a brittle implementation for creating unique PlateNames from an
% imaging dataset

    if nargin < 3 | isempty(tail_length)
        tail_length = 1;
    end

    if nargin < 2 | isempty(sep)
        sep = filesep;
    end

    offset = tail_length - 1;       
    seplocs = regexp(directory,sep);

    if offset < 0 || isempty(seplocs)
        error('Error in producing path tail. Improper path provided.');
    end

    lastsep = seplocs(end-offset); 
    tail = directory(lastsep+1:end);
end