#nullable enable
using System;
using System.Runtime.InteropServices;
using System.Runtime.InteropServices.Marshalling;

namespace SevenZipMenu;

[GeneratedComInterface]
[Guid("a88826f8-186f-4987-aade-ea0cef8fbfe8")]
[InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
internal partial interface IEnumExplorerCommand
{
    // Callers may pass NULL for pceltFetched when celt == 1, and an `out uint`
    // stub would write through it unconditionally.
    [PreserveSig]
    unsafe int Next(
        uint celt,
        [MarshalUsing(CountElementName = nameof(celt))][Out]
        IExplorerCommand?[] pUICommand,
        uint* pceltFetched);

    [PreserveSig]
    int Skip(uint celt);

    [PreserveSig]
    int Reset();

    [PreserveSig]
    int Clone(out IEnumExplorerCommand? ppEnum);
}
