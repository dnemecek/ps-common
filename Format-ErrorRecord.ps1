<#
.SYNOPSIS
    Vrati typ vyjimky, zpravu a zasobnik skriptu jednim radkem.

.PARAMETER Record
    ErrorRecord z catch bloku ($_).

.EXAMPLE
    . (Join-Path $PSScriptRoot 'common\Format-ErrorRecord.ps1')
    try { ... } catch { Format-ErrorRecord $_ }

.NOTES
    Nazev: Format-ErrorRecord.ps1
    Autor: David Nemecek
    Vytvoreno: 2026-12-18
    Mantinely: kontext (krok, objekt) doplnuje volajici do zpravy.
    Kontrola: radek obsahuje nazev typu vyjimky a ScriptStackTrace.
#>

function Format-ErrorRecord {
    param([System.Management.Automation.ErrorRecord]$Record)
    $stack = $Record.ScriptStackTrace -replace '\r?\n', ' <- '
    return ('{0}: {1} | {2}' -f $Record.Exception.GetType().FullName, $Record.Exception.Message, $stack)
}
