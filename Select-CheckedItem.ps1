<#
.SYNOPSIS
    Okno se zaskrtavacimi policky pro vyber polozek ze seznamu (Windows Forms).

.DESCRIPTION
    Zobrazi seznam polozek se zaskrtavacimi policky, filtrem podle textu a tlacitky OK a Storno.
    - Polozky s klicem v -CheckedKey jsou predem zaskrtnute.
    - Filtr zuzi zobrazeny seznam; zaskrtnuti skrytych polozek se zachova.
    - Vrati zaskrtnute polozky (puvodni objekty) v poradi vstupu; Storno nebo zavreni okna vrati prazdne pole.
    Vyzaduje graficke rozhrani (nefunguje na Server Core ani pres vzdalenou relaci). Na stdout nepise nic jineho.

.PARAMETER Item
    Polozky k vyberu.

.PARAMETER Title
    Titulek okna.

.PARAMETER DisplayProperty
    Vlastnost polozky zobrazena v seznamu. Vychozi Title.

.PARAMETER KeyProperty
    Vlastnost polozky, podle ktere se porovnava -CheckedKey. Vychozi Id.

.PARAMETER CheckedKey
    Klice polozek, ktere maji byt predem zaskrtnute.

.EXAMPLE
    . (Join-Path $PSScriptRoot 'common\Select-CheckedItem.ps1')
    $Picked = @(Select-CheckedItem -Item $Products -Title 'Select products' -CheckedKey $CurrentIds)

.NOTES
    Nazev: Select-CheckedItem.ps1
    Autor: David Nemecek
    Vytvoreno: 2026-12-18
    Mantinely: jen interaktivni spusteni; Windows PowerShell 5.1 (STA), Windows Forms.
    Kontrola: OK vrati presne zaskrtnute polozky vcetne skrytych filtrem; Storno vrati prazdne pole.
#>

function Select-CheckedItem {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)][AllowEmptyCollection()][object[]]$Item,
        [string]$Title = 'Select items',
        [string]$DisplayProperty = 'Title',
        [string]$KeyProperty = 'Id',
        [object[]]$CheckedKey = @()
    )
    Add-Type -AssemblyName System.Windows.Forms
    Add-Type -AssemblyName System.Drawing

    # Stav sdileny s obsluhou udalosti: zaskrtnute indexy vstupu, viditelne indexy, potlaceni ItemCheck pri plneni.
    $State = @{ Checked = New-Object 'System.Collections.Generic.HashSet[int]'; Visible = New-Object 'System.Collections.Generic.List[int]'; Filling = $false }
    for ($i = 0; $i -lt $Item.Count; $i++) {
        if ($CheckedKey -contains $Item[$i].$KeyProperty) { [void]$State.Checked.Add($i) }
    }

    $Form = New-Object System.Windows.Forms.Form
    $Form.Text = $Title
    $Form.Size = New-Object System.Drawing.Size(700, 700)
    $Form.StartPosition = 'CenterScreen'
    $Form.MinimizeBox = $false
    # Okno spustene z konzole se jinak muze otevrit za ni.
    $Form.TopMost = $true

    $Filter = New-Object System.Windows.Forms.TextBox
    $Filter.Dock = 'Top'

    $List = New-Object System.Windows.Forms.CheckedListBox
    $List.Dock = 'Fill'
    $List.CheckOnClick = $true
    $List.IntegralHeight = $false

    $Bottom = New-Object System.Windows.Forms.FlowLayoutPanel
    $Bottom.Dock = 'Bottom'
    $Bottom.FlowDirection = 'RightToLeft'
    $Bottom.Height = 40
    $Cancel = New-Object System.Windows.Forms.Button
    $Cancel.Text = 'Cancel'
    $Cancel.DialogResult = 'Cancel'
    $Ok = New-Object System.Windows.Forms.Button
    $Ok.Text = 'OK'
    $Ok.DialogResult = 'OK'
    $Count = New-Object System.Windows.Forms.Label
    $Count.AutoSize = $true
    $Count.Padding = New-Object System.Windows.Forms.Padding(0, 8, 20, 0)
    $Bottom.Controls.AddRange(@($Cancel, $Ok, $Count))
    # Bez AcceptButton: Enter ve filtru okno nezavre.
    $Form.CancelButton = $Cancel

    # Naplni seznam polozkami odpovidajicimi filtru a obnovi jejich zaskrtnuti.
    $Fill = {
        $State.Filling = $true
        $List.BeginUpdate()
        $List.Items.Clear()
        $State.Visible.Clear()
        for ($i = 0; $i -lt $Item.Count; $i++) {
            $Text = [string]$Item[$i].$DisplayProperty
            if ($Filter.Text -and $Text.IndexOf($Filter.Text, [System.StringComparison]::OrdinalIgnoreCase) -lt 0) { continue }
            $Row = $List.Items.Add($Text)
            $State.Visible.Add($i)
            if ($State.Checked.Contains($i)) { $List.SetItemChecked($Row, $true) }
        }
        $List.EndUpdate()
        $State.Filling = $false
        $Count.Text = 'Checked: {0}' -f $State.Checked.Count
    }
    $List.add_ItemCheck({
        param($Source, $E)
        if ($State.Filling) { return }
        $Index = $State.Visible[$E.Index]
        if ($E.NewValue -eq 'Checked') { [void]$State.Checked.Add($Index) } else { [void]$State.Checked.Remove($Index) }
        $Count.Text = 'Checked: {0}' -f $State.Checked.Count
    })
    $Filter.add_TextChanged({ & $Fill })

    $Form.Controls.Add($List)
    $Form.Controls.Add($Filter)
    $Form.Controls.Add($Bottom)
    & $Fill

    $Result = $Form.ShowDialog()
    $Form.Dispose()
    if ($Result -ne 'OK') { return @() }
    return @(for ($i = 0; $i -lt $Item.Count; $i++) { if ($State.Checked.Contains($i)) { $Item[$i] } })
}
