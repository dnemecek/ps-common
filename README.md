# ps-common

Sdílené PowerShell moduly pro obecné skripty. Přidává se jako git submodul `common/` do jednotlivých skriptových repozitářů.

## Moduly

| Modul | Popis |
|---|---|
| `Add-Log.ps1` | Obecná logovací funkce. Formát: `[YYYY-MM-DD HH:mm:ss.fff] (+n.nnn) [LEVEL] Message` |
| `ConvertTo-Ascii.ps1` | Převod textu na ASCII (odstraní diakritiku, ostatní ne-ASCII znaky nahradí `?`). |
| `Format-ErrorRecord.ps1` | Typ výjimky, zpráva a zásobník skriptu jedním řádkem. |
| `Select-CheckedItem.ps1` | Okno se zaškrtávacími políčky a filtrem pro výběr položek (Windows Forms, jen interaktivně). |
| `Write-RunLog.ps1` | Zápis do detailního a hlavního logu běhu přes Add-Log (vyžaduje Add-Log.ps1 a ConvertTo-Ascii.ps1). |

## Použití

```powershell
# Import v PS skriptu
. (Join-Path $PSScriptRoot 'common\Add-Log.ps1')

# Volání
Add-Log -Message "Script started" -LogFile $logFile -StartTime $startTime
Add-Log "Error" -Level ERROR -LogFile $logFile -StartTime $startTime
```

## Přidání do repozitáře

```bash
git submodule add https://github.com/dnemecek/ps-common.git common
```

## Autor

David Němeček
