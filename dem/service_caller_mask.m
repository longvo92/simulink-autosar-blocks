function service_caller_mask(block, operation, portName, specification, sampleTime)
%SERVICE_CALLER_MASK Initialize one fixed-operation plain Function Caller.
% GetEventUdsStatus: DiagnosticInfo operation of AUTOSAR 4.3+ / R22-11.
% GetEventFailed: DiagnosticInfo operation of AUTOSAR 4.2 (boolean result).
assert(ismember(operation, {'GetEventUdsStatus','GetEventFailed','ReadBlock','WriteBlock'}), ...
    'Sample:CallerOperation', 'Unsupported service operation.');
isDemQuery = ismember(operation, {'GetEventUdsStatus','GetEventFailed'});
functionName = [portName '_' operation];
assert(ischar(portName) && isrow(portName) && isvarname(portName) && ...
    strlength(string(functionName)) <= namelengthmax, 'Sample:CallerPortName', ...
    'Client port must be a valid identifier with room for the operation suffix.');
validateattributes(sampleTime, {'double'}, {'real','scalar','finite'}, ...
    operation, 'SampleTime');
assert(sampleTime == -1 || sampleTime > 0, 'Sample:CallerSampleTime', ...
    'Sample time must be -1 (inherited) or a positive period in seconds.');
if strcmp(operation, 'WriteBlock')
    assert(sampleTime == -1, 'Sample:CallerSampleTime', ...
        'WriteBlock has an input and must inherit sample time (-1).');
end
if ~isDemQuery
    assert(ischar(specification) && isrow(specification) && ...
        ~isempty(strtrim(specification)), 'Sample:CallerSpecification', ...
        'Specify a nonempty payload type/size expression.');
    value = slResolve(specification, block);
    assert(~isempty(value), 'Sample:CallerSpecification', ...
        'The payload specification must resolve to a nonempty value.');
end
switch operation
    case {'GetEventUdsStatus', 'GetEventFailed'}
        callers = find_system(block, 'SearchDepth', 1, 'LookUnderMasks', 'all', ...
            'FollowLinks', 'on', 'BlockType', 'FunctionCaller');
        assert(isscalar(callers), 'Sample:DemCaller', 'Expected one DEM query caller.');
        block = callers{1};
        if strcmp(operation, 'GetEventUdsStatus')
            prototype = ['[UDSStatusByte, ERR] = ' functionName '()'];
            outputs = 'uint8(0), uint8(0)';
        else
            prototype = ['[EventFailed, ERR] = ' functionName '()'];
            outputs = 'false, uint8(0)';
        end
        inputs = '';
    case 'ReadBlock'
        prototype = ['[NvM_DstPtr, ERR] = ' functionName '()'];
        inputs = '';
        outputs = [specification ', uint8(0)'];
    case 'WriteBlock'
        prototype = ['ERR = ' functionName '(SrcPtr)'];
        inputs = specification;
        outputs = 'uint8(0)';
end
parameters = {'FunctionPrototype', prototype; ...
    'InputArgumentSpecifications', inputs; 'OutputArgumentSpecifications', outputs};
for index = 1:size(parameters, 1)
    if ~strcmp(get_param(block, parameters{index, 1}), parameters{index, 2})
        set_param(block, parameters{index, 1}, parameters{index, 2});
    end
end
end
