function setup_blocks()
%SETUP_BLOCKS Add the block libraries to the MATLAB path for this session.
% To keep them on the path for later sessions, run savepath afterwards.
root = fileparts(mfilename('fullpath'));
addpath(fullfile(root, 'dem'));
fprintf('Block libraries ready. Open the DEM library with open_dem_services.\n');
end
