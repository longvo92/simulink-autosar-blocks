# Simulink AUTOSAR blocks

Simulink library blocks for AUTOSAR Classic software components. Each library has its own folder.

| Library | Folder | Contents |
|---|---|---|
| `DemServiceBlocks` | `dem/` | Diagnostic Event Manager (DEM) service calls |

## Get started

Requires MATLAB and Simulink R2024a or later. AUTOSAR Blockset and Embedded Coder are needed to map the calls and generate AUTOSAR code.

1. Download or clone this repository. Keep `dem/` and its `help/` subfolder together: the masks use the MATLAB helpers and local help beside the library.
2. In MATLAB, go to the repository folder and run:

   ```matlab
   setup_blocks
   open_dem_services
   ```

3. Drag a block into your model and set **Client port name** in its mask.

Click **Help** in a block mask for its block reference, parameter guidance, AUTOSAR mapping and author information. You can also open the [local block reference](dem/help/dem-services.html) directly in a browser; it works offline.

## DEM blocks

![DEM blocks](docs/dem-blocks.png)

| Block | AUTOSAR release | Operation called | Outputs |
|---|---|---|---|
| `DEM_GetEventFailed` | 4.3+ / R22-11 | `GetEventUdsStatus`, then bit 0 (TestFailed) | `EventFailed`, `ERR` |
| `DEM_GetEventFailed_R42` | 4.2 | `GetEventFailed` | `EventFailed`, `ERR` |
| `DEM_SetEventStatus` | Both | `SetEventStatus` | `ERR` |

The two query blocks return the same flag. Choose the one whose operation your Dem provides; some vendors keep `GetEventFailed` in later releases.

`ERR` is the RTE return value. Use `EventFailed` only when `ERR` is 0 (`E_OK`).

### Map the calls

In the AUTOSAR Code Mappings of your component, map each function to your client port:

| Function | Interface | Arguments |
|---|---|---|
| `<Port>_SetEventStatus` | `DiagnosticMonitor` | `EventStatus` In, `ERR` Error |
| `<Port>_GetEventUdsStatus` | `DiagnosticInfo` | `UDSStatusByte` Out, `ERR` Error |
| `<Port>_GetEventFailed` | `DiagnosticInfo` | `EventFailed` Out, `ERR` Error |

With the port name `DiagnosticMonitor_MyEvent`, the 4.2 block generates this call:

```c
Rte_Call_DiagnosticMonitor_MyEvent_GetEventFailed(&EventFailed);
```

To simulate, add a Simulink Function with the same name as the call, or a service implementation.

## Limits

Checked in R2024a by simulation with stub services and by code generation for AUTOSAR 4.2 and 4.4. Not tested with a real Dem or on an ECU.

## License

[MIT](LICENSE)
