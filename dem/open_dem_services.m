function open_dem_services()
%OPEN_DEM_SERVICES Open the DEM service block library.
% Run setup_blocks once per MATLAB session first, so the mask helpers are on the path.
%
% DEM_SetEventStatus      All supported releases. Calls <PortName>_SetEventStatus on
%                         every sample hit. EventStatus is a scalar uint8 or integer
%                         enum (0 = PASSED, 1 = FAILED). Sample time is inherited.
% DEM_GetEventFailed      AUTOSAR 4.3+ / R22-11. Calls <PortName>_GetEventUdsStatus
%                         and extracts bit 0 (UDS TestFailed, mask 0x01).
% DEM_GetEventFailed_R42  AUTOSAR 4.2. Calls <PortName>_GetEventFailed, which returns
%                         the same flag as a boolean. No bit extraction.
%
% ERR (uint8) is the RTE return value; 0 = E_OK. EventFailed is meaningful only when
% ERR is 0. Pick the query block that matches the operation your Dem provides; a
% vendor Dem may keep GetEventFailed in later releases.
%
% In the AUTOSAR Code Mappings, map each function to your client port and operation:
%   SetEventStatus     DiagnosticMonitor  EventStatus In,    ERR Error
%   GetEventUdsStatus  DiagnosticInfo     UDSStatusByte Out, ERR Error
%   GetEventFailed     DiagnosticInfo     EventFailed Out,   ERR Error
% Select the schema on the owning component model, not on the library:
%   set_param('MySwc', 'AutosarSchemaVersion', '4.2');
% Simulation needs a matching Simulink Function or a service implementation.
open_system('DemServiceBlocks');
end
