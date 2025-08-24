<# ============================
   Catppuccin Mocha (Dark) for SharePoint Online
   - Publishes 3 themes: Mauve / Blue / Green accents
   - Optional: applies a chosen theme to a site
   ============================ #>

# --- 0) Config ---
$AdminUrl = "https://YOUR-TENANT-admin.sharepoint.com"

# Set this to the Communication Site you want to theme (leave empty to skip apply step)
# Example: https://<tenant>.sharepoint.com/sites/Comms
$SiteUrl  = ""   # <-- put your site URL here if you want the script to apply the theme

$ThemeNames = @{
  Mauve = "Catppuccin Mocha - Mauve"
  Blue  = "Catppuccin Mocha - Blue"
  Green = "Catppuccin Mocha - Green"
}

# --- 1) Ensure modules ---
function Ensure-Module($Name) {
  if (-not (Get-Module -ListAvailable -Name $Name)) {
    Write-Host "Installing module $Name..." -ForegroundColor Yellow
    Install-Module $Name -Scope CurrentUser -Force -AllowClobber
  }
}
Ensure-Module -Name Microsoft.Online.SharePoint.PowerShell   # SPO Mgmt Shell
Ensure-Module -Name PnP.PowerShell                           # For apply step

# --- 2) Connect to tenant admin ---
Connect-SPOService -Url $AdminUrl

# --- 3) Define base Mocha neutrals & text (dark surfaces) ---
# Mapping note:
#   - In inverted (dark) SPO themes, 'white' behaves like the page background; map it to Mocha 'base'
#   - 'black' is used by text slots; map it to Mocha 'text'
#   This aligns with Fluent/SharePoint theming slot behavior for dark variants.
$mochaNeutrals = @{
  # Surfaces (dark → lighter cards)
  "neutralLighterAlt"    = "#313244"  # Surface0
  "neutralLighter"       = "#45475a"  # Surface1
  "neutralLight"         = "#585b70"  # Surface2
  "neutralQuaternaryAlt" = "#6c7086"  # Overlay0
  "neutralQuaternary"    = "#7f849c"  # Overlay1
  "neutralTertiaryAlt"   = "#9399b2"  # Overlay2
  "neutralTertiary"      = "#a6adc8"  # Subtext0
  "neutralSecondaryAlt"  = "#bac2de"  # Subtext1
  "neutralSecondary"     = "#cdd6f4"  # Text
  "neutralPrimaryAlt"    = "#cdd6f4"  # Text
  "neutralPrimary"       = "#cdd6f4"  # Text
  "neutralDark"          = "#cdd6f4"  # Text

  # Base “white/black” mapping for inverted dark theme
  "white"                = "#1e1e2e"  # Base (page background)
  "black"                = "#cdd6f4"  # Text

  # Helpful extras respected by SPO theming
  "primaryBackground"    = "#1e1e2e"  # Base
  "primaryText"          = "#cdd6f4"  # Text
}

# --- 4) Build three accent palettes using Mocha colors ---
function New-MochaPalette {
  param(
    [Parameter(Mandatory=$true)][string]$ThemePrimary,
    [Parameter(Mandatory=$true)][Hashtable]$Neutrals
  )
  # Accent ramp: keep values within Mocha accents for a cohesive look
  $accent = @{
    "themePrimary"    = $ThemePrimary
    "themeLighterAlt" = "#f5e0dc"  # Rosewater
    "themeLighter"    = "#f5c2e7"  # Pink
    "themeLight"      = "#b4befe"  # Lavender
    "themeTertiary"   = $ThemePrimary
    "themeSecondary"  = "#89b4fa"  # Blue
    "themeDarkAlt"    = "#74c7ec"  # Sapphire
    "themeDark"       = "#89dceb"  # Sky
    "themeDarker"     = "#94e2d5"  # Teal
  }
  return ($accent + $Neutrals)
}

$paletteMauve = New-MochaPalette -ThemePrimary "#cba6f7" -Neutrals $mochaNeutrals  # Mauve
$paletteBlue  = New-MochaPalette -ThemePrimary "#89b4fa" -Neutrals $mochaNeutrals  # Blue
$paletteGreen = New-MochaPalette -ThemePrimary "#a6e3a1" -Neutrals $mochaNeutrals  # Green

# --- 5) Publish themes (dark = IsInverted $true) ---
Add-SPOTheme -Identity $ThemeNames.Mauve -Palette $paletteMauve -IsInverted $true -Overwrite
Add-SPOTheme -Identity $ThemeNames.Blue  -Palette $paletteBlue  -IsInverted $true -Overwrite
Add-SPOTheme -Identity $ThemeNames.Green -Palette $paletteGreen -IsInverted $true -Overwrite

Write-Host "✅ Published themes to tenant: $($ThemeNames.Mauve), $($ThemeNames.Blue), $($ThemeNames.Green)." -ForegroundColor Green
Write-Host "You can now pick them in the site: Settings → Change the look → Theme." -ForegroundColor Green

# # --- 6) (Optional) Apply a theme to a specific site ---
# if ($SiteUrl -and $SiteUrl.Trim() -ne "") {
#   Write-Host "Connecting to $SiteUrl to apply theme..." -ForegroundColor Yellow
#   Connect-PnPOnline -Url $SiteUrl -Interactive
#   # Pick ONE of the following:
#   $themeToApply = $ThemeNames.Mauve   # or $ThemeNames.Blue or $ThemeNames.Green
#   Set-PnPWebTheme -Theme $themeToApply
#   Write-Host "✅ Applied theme '$themeToApply' to $SiteUrl" -ForegroundColor Green
# } else {
#   Write-Host "ℹ️  Skipping apply step (no SiteUrl provided). To auto-apply, set '$SiteUrl' and re-run." -ForegroundColor Yellow
# }
