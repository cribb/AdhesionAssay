% Location where original videos are stored in zip stacks
datadir = 'K:\expts\AdhesionAssay\VideoDataArchive';

rootdir = 'K:\expts\AdhesionAssay\imaging_char\auto_FOV-deleteme';

% Temporary directory for images when first extracted
basetmp_dir = 'C:\Users\cribb\Documents\MATLAB\tmp';

% final destination directory for all extracted images
destdir = [rootdir filesep 'firstframes'];

cd(datadir);

filelist = dir('**/*.zip');
                                   
for k = 1:length(filelist)

    file = filelist(k);
    if file.isdir
        continue
    end

    zipfullname = fullfile(file.folder, file.name);  
    expt_name = pathtail(file.folder, filesep);
    expt_path = fullfile(destdir, expt_name);
    frameone_name = "frame00001.pgm";
    imageout_name = [file.name(1:end-4), '_00001.pgm'];
    outfile = fullfile(expt_path, imageout_name);

    if ~isfolder(expt_path)
        mkdir(expt_path);
        pause(1)
    end
    

    tmp_dir = fullfile(basetmp_dir, "__tmp__" + string(k));
    mkdir(tmp_dir)
    pause(1)

    % build the system command to extract the first from from a zip
    % file using 7zip
    zip7 = '"C:\Program Files\7-Zip\7z.exe" ';
    archiveclause = [' e ', '"', zipfullname, '" '];
    frameclause = [' "', frameone_name, '" '];
    outdirclause = [' -o', '"', tmp_dir, '" '];
    options = ' -mmt8 -y';

    % 7z e archive.zip frame00001.pgm -o"C:\temp" -y -mmt8
    zipcommand = [zip7, archiveclause, frameclause, outdirclause, options];
    zipcommand = join(zipcommand,'');
    disp("zipcommand:");
    disp(zipcommand);

    % run the zip command for the current file
    [status,msg] = system(zipcommand);
    if status ~= 0
        error("7z failed:\n%s", msg)
    end
    
    temp_image_path = fullfile(tmp_dir, frameone_name);

    disp(join(["expt_path: " expt_path],''))
    disp(join(["temp_image_path: ", temp_image_path],''));
    disp(['outfile:         ', outfile]);

    % set up a controlled wait for file updates to OS (networked
    % file system necessitates this to avoid race condition
    for n = 1:50
        if isfile(temp_image_path) && isfolder(expt_path)
            pause(0.1)
            disp(['Waited ' num2str(n*0.1) ' seconds before continuing.']);
            break
        end
        pause(0.1)
    end        

    movefile(temp_image_path, outfile);

    rmdir(tmp_dir, 's');

    % pause(0.01)

end

cd(rootdir);


% helper function(s)
function tail = pathtail(directory, sep)
    if nargin < 2 | isempty(sep)
        sep = filesep;
    end

    seplocs = regexp(directory,sep);
    lastsep = seplocs(end); 
    tail = directory(lastsep+1:end);
end

