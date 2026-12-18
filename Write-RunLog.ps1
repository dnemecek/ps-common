<#
.SYNOPSIS
    Zapise zpravu do detailniho logu behu, s -Main i do hlavniho logu (souhrn behu).

.DESCRIPTION
    Obal nad Add-Log pro skripty se dvema logy (main.log a detail_<cas>_<PID>.log).
    Text prevede na ASCII (ConvertTo-Ascii). Na stdout nepise nic (Ansible-ready).
    Vyzaduje nactene common\Add-Log.ps1 a common\ConvertTo-Ascii.ps1.

.PARAMETER Message
    Text zpravy.

.PARAMETER Level
    INFO, WARNING, ERROR, FATAL. Vychozi INFO.

.PARAMETER Main
    Zapsat i do hlavniho logu.

.PARAMETER MainLog
    Cesta k hlavnimu logu.

.PARAMETER DetailLog
    Cesta k detailnimu logu.

.PARAMETER StartTime
    Cas startu skriptu (elapsed v logu).

.EXAMPLE
    $PSDefaultParameterValues['Write-RunLog:MainLog'] = $MainLog
    $PSDefaultParameterValues['Write-RunLog:DetailLog'] = $DetailLog
    $PSDefaultParameterValues['Write-RunLog:StartTime'] = $StartTime
    Write-RunLog 'Start' -Main

.NOTES
    Nazev: Write-RunLog.ps1
    Autor: David Nemecek
    Vytvoreno: 2026-12-18
    Mantinely: hlavni log se pise prvni, aby souhrn a chyba zustaly, i kdyz detailni log zapsat nejde.
    Kontrola: radek je v detailnim logu, s -Main i v hlavnim.
#>

function Write-RunLog {
    param(
        [Parameter(Mandatory = $true, Position = 0)][string]$Message,
        [ValidateSet('INFO', 'WARNING', 'ERROR', 'FATAL')][string]$Level = 'INFO',
        [switch]$Main,
        [Parameter(Mandatory = $true)][string]$MainLog,
        [Parameter(Mandatory = $true)][string]$DetailLog,
        [Parameter(Mandatory = $true)][datetime]$StartTime
    )
    $text = ConvertTo-Ascii $Message
    if ($Main) { Add-Log $text -Level $Level -LogFile $MainLog -StartTime $StartTime }
    Add-Log $text -Level $Level -LogFile $DetailLog -StartTime $StartTime
}
