#nullable enable
using System;
using System.Runtime.InteropServices;
using System.Runtime.InteropServices.Marshalling;

namespace SevenZipMenu;

internal static class DllExports
{
    private static readonly StrategyBasedComWrappers s_comWrappers = new();

    [UnmanagedCallersOnly(EntryPoint = "DllGetClassObject")]
    public static unsafe int DllGetClassObject(Guid* rclsid, Guid* riid, nint* ppv)
    {
        *ppv = 0;

        if (*rclsid != SevenZipRootCommand.CLSID)
            return unchecked((int)0x80040111); // CLASS_E_CLASSNOTAVAILABLE

        try
        {
            var factory = new SevenZipClassFactory();
            nint comPtr = s_comWrappers.GetOrCreateComInterfaceForObject(factory, CreateComInterfaceFlags.None);

            Guid iid = *riid;
            int hr = Marshal.QueryInterface(comPtr, in iid, out nint result);
            Marshal.Release(comPtr);

            if (hr < 0)
                return hr;

            *ppv = result;
            return 0;
        }
        catch (Exception ex)
        {
            return Marshal.GetHRForException(ex);
        }
    }

    // The statically linked Native AOT runtime can't be torn down; unloading the DLL
    // while its GC and finalizer threads run would crash the host.
    [UnmanagedCallersOnly(EntryPoint = "DllCanUnloadNow")]
    public static int DllCanUnloadNow() => 1; // S_FALSE
}
