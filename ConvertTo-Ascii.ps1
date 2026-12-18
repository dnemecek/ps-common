<#
.SYNOPSIS
    Prevede text na ASCII: odstrani diakritiku, ostatni ne-ASCII znaky nahradi otaznikem.

.DESCRIPTION
    Pro logy a JSON vystup skriptu (ASCII, Ansible-ready), kdyz text pochazi z lokalizovaneho systemu
    (napr. ceske nazvy skupin nebo aktualizaci).

.PARAMETER Text
    Vstupni text.

.EXAMPLE
    . (Join-Path $PSScriptRoot 'common\ConvertTo-Ascii.ps1')
    ConvertTo-Ascii 'Vsechny pocitace'

.NOTES
    Nazev: ConvertTo-Ascii.ps1
    Autor: David Nemecek
    Vytvoreno: 2026-12-18
    Kontrola: text s diakritikou -> stejny text bez diakritiky.
#>

function ConvertTo-Ascii {
    param([string]$Text)
    $decomposed = $Text.Normalize([System.Text.NormalizationForm]::FormD)
    return ($decomposed -replace '\p{Mn}', '' -replace '[^\x20-\x7E]', '?')
}
