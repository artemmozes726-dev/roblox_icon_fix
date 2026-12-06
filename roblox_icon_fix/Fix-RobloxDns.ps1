[CmdletBinding()]
param(
    [switch]$DiagnoseOnly,
    [switch]$Revert,
    [switch]$Force
)

# Helper to build Cyrillic strings without raw UTF-8/1251 mojibake issues in PS 5.1
function S([int[]]$codes) {
    -join ($codes | ForEach-Object { [char]$_ })
}

# Strings
$TxtNotAdmin      = S @(0x0421,0x043A,0x0440,0x0438,0x043F,0x0442,0x0020,0x0437,0x0430,0x043F,0x0443,0x0449,0x0435,0x043D,0x0020,0x0431,0x0435,0x0437,0x0020,0x043F,0x0440,0x0430,0x0432,0x0020,0x0430,0x0434,0x043C,0x0438,0x043D,0x0438,0x0441,0x0442,0x0440,0x0430,0x0442,0x043E,0x0440,0x0430,0x002E,0x0020,0x041F,0x0435,0x0440,0x0435,0x0437,0x0430,0x043F,0x0443,0x0441,0x043A,0x0020,0x043E,0x0442,0x0020,0x0438,0x043C,0x0435,0x043D,0x0438,0x0020,0x0430,0x0434,0x043C,0x0438,0x043D,0x0438,0x0441,0x0442,0x0440,0x0430,0x0442,0x043E,0x0440,0x0430,0x002E,0x002E,0x002E)
$TxtElevFail      = S @(0x041D,0x0435,0x0020,0x0443,0x0434,0x0430,0x043B,0x043E,0x0441,0x044C,0x0020,0x0437,0x0430,0x043F,0x0440,0x043E,0x0441,0x0438,0x0442,0x044C,0x0020,0x043F,0x0440,0x0430,0x0432,0x0430,0x0020,0x0430,0x0434,0x043C,0x0438,0x043D,0x0438,0x0441,0x0442,0x0440,0x0430,0x0442,0x043E,0x0440,0x0430)
$TxtPressEnter    = S @(0x041D,0x0430,0x0436,0x043C,0x0438,0x0442,0x0435,0x0020,0x0045,0x006E,0x0074,0x0065,0x0072,0x0020,0x0434,0x043B,0x044F,0x0020,0x0432,0x044B,0x0445,0x043E,0x0434,0x0430)
$TxtMissingCmds   = S @(0x041E,0x0442,0x0441,0x0443,0x0442,0x0441,0x0442,0x0432,0x0443,0x044E,0x0442,0x0020,0x043A,0x043E,0x043C,0x0430,0x043D,0x0434,0x043B,0x0435,0x0442,0x044B)
$TxtWin7Hint      = S @(0x0421,0x043A,0x0440,0x0438,0x043F,0x0442,0x0020,0x0440,0x0430,0x0441,0x0441,0x0447,0x0438,0x0442,0x0430,0x043D,0x0020,0x043D,0x0430,0x0020,0x0057,0x0069,0x006E,0x0064,0x006F,0x0077,0x0073,0x0020,0x0031,0x0030,0x002F,0x0031,0x0031,0x002E,0x0020,0x0412,0x0020,0x0057,0x0069,0x006E,0x0064,0x006F,0x0077,0x0073,0x0020,0x0037,0x0020,0x043C,0x043E,0x0434,0x0443,0x043B,0x0438,0x0020,0x0441,0x0435,0x0442,0x0438,0x0020,0x0438,0x0020,0x0044,0x004E,0x0053,0x0020,0x043D,0x0435,0x0434,0x043E,0x0441,0x0442,0x0443,0x043F,0x043D,0x044B)
$TxtNoRecords     = S @(0x0041,0x002D,0x0437,0x0430,0x043F,0x0438,0x0441,0x0438,0x0020,0x043D,0x0435,0x0020,0x043D,0x0430,0x0439,0x0434,0x0435,0x043D,0x044B)
$TxtNotDetected   = S @(0x041D,0x0435,0x0020,0x043E,0x043F,0x0440,0x0435,0x0434,0x0435,0x043B,0x0451,0x043D)
$TxtBackupSaved   = S @(0x0420,0x0435,0x0437,0x0435,0x0440,0x0432,0x043D,0x0430,0x044F,0x0020,0x043A,0x043E,0x043F,0x0438,0x044F,0x0020,0x0441,0x043E,0x0445,0x0440,0x0430,0x043D,0x0435,0x043D,0x0430)
$TxtRevertTitle   = S @(0x041E,0x0442,0x043A,0x0430,0x0442,0x0020,0x043D,0x0430,0x0441,0x0442,0x0440,0x043E,0x0435,0x043A,0x0020,0x0044,0x004E,0x0053)
$TxtNoBackup      = S @(0x0424,0x0430,0x0439,0x043B,0x0020,0x0440,0x0435,0x0437,0x0435,0x0440,0x0432,0x043D,0x043E,0x0439,0x0020,0x043A,0x043E,0x043F,0x0438,0x0438,0x0020,0x043D,0x0435,0x0020,0x043D,0x0430,0x0439,0x0434,0x0435,0x043D)
$TxtReadBackupErr = S @(0x041E,0x0448,0x0438,0x0431,0x043A,0x0430,0x0020,0x0447,0x0442,0x0435,0x043D,0x0438,0x044F,0x0020,0x0431,0x044D,0x043A,0x0430,0x043F,0x0430)
$TxtIfaceMissing  = S @(0x0418,0x043D,0x0442,0x0435,0x0440,0x0444,0x0435,0x0439,0x0441,0x0020,0x043D,0x0435,0x0020,0x043D,0x0430,0x0439,0x0434,0x0435,0x043D,0x002C,0x0020,0x043F,0x0440,0x043E,0x043F,0x0443,0x0449,0x0435,0x043D)
$TxtRestoredDns   = S @(0x0412,0x043E,0x0441,0x0441,0x0442,0x0430,0x043D,0x043E,0x0432,0x043B,0x0435,0x043D,0x0020,0x0044,0x004E,0x0053)
$TxtResetDhcp     = S @(0x0412,0x043E,0x0437,0x0432,0x0440,0x0430,0x0449,0x0451,0x006E,0x0020,0x0430,0x0432,0x0442,0x043E,0x0020,0x0044,0x004E,0x0053,0x0020,0x0028,0x0044,0x0048,0x0043,0x0050,0x0029)
$TxtRevertErr     = S @(0x041E,0x0448,0x0438,0x0431,0x043A,0x0430,0x0020,0x043E,0x0442,0x043A,0x0430,0x0442,0x0430)
$TxtCacheFlushed  = S @(0x041A,0x044D,0x0448,0x0020,0x0044,0x004E,0x0053,0x0020,0x043E,0x0447,0x0438,0x0449,0x0435,0x043D)
$TxtStep1         = S @(0x0031,0x002E,0x0020,0x041F,0x0440,0x043E,0x0432,0x0435,0x0440,0x043A,0x0430,0x0020,0x0056,0x0050,0x004E,0x0020,0x0438,0x0020,0x043F,0x0440,0x043E,0x043A,0x0441,0x0438)
$TxtVpnFound      = S @(0x041D,0x0430,0x0439,0x0434,0x0435,0x043D,0x0020,0x0056,0x0050,0x004E,0x002D,0x0438,0x043D,0x0442,0x0435,0x0440,0x0444,0x0435,0x0439,0x0441)
$TxtNoVpn         = S @(0x0056,0x0050,0x004E,0x002D,0x0430,0x0434,0x0430,0x043F,0x0442,0x0435,0x0440,0x044B,0x0020,0x043D,0x0435,0x0020,0x043D,0x0430,0x0439,0x0434,0x0435,0x043D,0x044B)
$TxtProxyOn       = S @(0x041F,0x0440,0x043E,0x043A,0x0441,0x0438,0x0020,0x0432,0x043A,0x043B,0x044E,0x0447,0x0451,0x043D)
$TxtProxyOff      = S @(0x041F,0x0440,0x043E,0x043A,0x0441,0x0438,0x0020,0x043E,0x0442,0x043A,0x043B,0x044E,0x0447,0x0451,0x043D)
$TxtStep2         = S @(0x0032,0x002E,0x0020,0x041F,0x0440,0x043E,0x0432,0x0435,0x0440,0x043A,0x0430,0x0020,0x0444,0x0430,0x0439,0x043B,0x0430,0x0020,0x0068,0x006F,0x0073,0x0074,0x0073)
$TxtHostsWarn     = S @(0x0412,0x0020,0x0068,0x006F,0x0073,0x0074,0x0073,0x0020,0x043D,0x0430,0x0439,0x0434,0x0435,0x043D,0x044B,0x0020,0x0437,0x0430,0x043F,0x0438,0x0441,0x0438,0x0020,0x043F,0x043E,0x0020,0x0072,0x006F,0x0062,0x006C,0x006F,0x0078,0x002F,0x0072,0x0062,0x0078,0x0063,0x0064,0x006E)
$TxtHostsLine     = S @(0x0421,0x0442,0x0440,0x043E,0x043A,0x0430)
$TxtHostsOk       = S @(0x0417,0x0430,0x043F,0x0438,0x0441,0x0435,0x0439,0x0020,0x0072,0x006F,0x0062,0x006C,0x006F,0x0078,0x002F,0x0072,0x0062,0x0078,0x0063,0x0064,0x006E,0x0020,0x0432,0x0020,0x0068,0x006F,0x0073,0x0074,0x0073,0x0020,0x043D,0x0435,0x0020,0x043D,0x0430,0x0439,0x0434,0x0435,0x043D,0x043E)
$TxtStep3         = S @(0x0033,0x002E,0x0020,0x0422,0x0435,0x043A,0x0443,0x0449,0x0438,0x0435,0x0020,0x0044,0x004E,0x0053,0x0020,0x0430,0x043A,0x0442,0x0438,0x0432,0x043D,0x044B,0x0445,0x0020,0x0438,0x043D,0x0442,0x0435,0x0440,0x0444,0x0435,0x0439,0x0441,0x043E,0x0432)
$TxtNoActiveIf    = S @(0x041D,0x0435,0x0442,0x0020,0x0430,0x043A,0x0442,0x0438,0x0432,0x043D,0x044B,0x0445,0x0020,0x0438,0x043D,0x0442,0x0435,0x0440,0x0444,0x0435,0x0439,0x0441,0x043E,0x0432)
$TxtDhcpDefault   = S @(0x0044,0x0048,0x0043,0x0050,0x0020,0x002F,0x0020,0x0430,0x0432,0x0442,0x043E)
$TxtNotSet        = S @(0x043D,0x0435,0x0020,0x0437,0x0430,0x0434,0x0430,0x043D)
$TxtStep4         = S @(0x0034,0x002E,0x0020,0x0420,0x0435,0x0437,0x043E,0x043B,0x0432,0x0020,0x0442,0x0435,0x043A,0x0443,0x0449,0x0438,0x043C,0x0020,0x0044,0x004E,0x0053)
$TxtResolveOk     = S @(0x0420,0x0435,0x0437,0x043E,0x043B,0x0432,0x0020,0x0443,0x0441,0x043F,0x0435,0x0448,0x0435,0x043D,0x0020,0x0437,0x0430)
$TxtMs            = S @(0x043C,0x0441)
$TxtResolveFail   = S @(0x0420,0x0435,0x0437,0x043E,0x043B,0x0432,0x0020,0x043D,0x0435,0x0020,0x0443,0x0434,0x0430,0x043B,0x0441,0x044F)
$TxtStep5         = S @(0x0035,0x002E,0x0020,0x0417,0x0430,0x0433,0x0440,0x0443,0x0437,0x043A,0x0430,0x0020,0x043A,0x0430,0x0440,0x0442,0x0438,0x043D,0x043A,0x0438,0x0020,0x0441,0x0020,0x0072,0x0062,0x0078,0x0063,0x0064,0x006E,0x002E,0x0063,0x006F,0x006D)
$TxtImgOk         = S @(0x041A,0x0430,0x0440,0x0442,0x0438,0x043D,0x043A,0x0430,0x0020,0x0437,0x0430,0x0433,0x0440,0x0443,0x0436,0x0435,0x043D,0x0430,0x0020,0x0437,0x0430)
$TxtBytes         = S @(0x0431,0x0430,0x0439,0x0442)
$TxtImgFail       = S @(0x041A,0x0430,0x0440,0x0442,0x0438,0x043D,0x043A,0x0430,0x0020,0x043D,0x0435,0x0020,0x0437,0x0430,0x0433,0x0440,0x0443,0x0436,0x0435,0x043D,0x0430)
$TxtStep6         = S @(0x0036,0x002E,0x0020,0x041F,0x0440,0x043E,0x0432,0x0435,0x0440,0x043A,0x0430,0x0020,0x043C,0x0430,0x0440,0x0448,0x0440,0x0443,0x0442,0x0438,0x0437,0x0430,0x0446,0x0438,0x0438,0x0020,0x0028,0x0053,0x0070,0x006C,0x0069,0x0074,0x0020,0x0054,0x0075,0x006E,0x006E,0x0065,0x006C,0x0069,0x006E,0x0067,0x0029)
$TxtRouteRoblox   = S @(0x041C,0x0430,0x0440,0x0448,0x0440,0x0443,0x0442,0x0020,0x043A,0x0020,0x0072,0x006F,0x0062,0x006C,0x006F,0x0078,0x002E,0x0063,0x006F,0x006D)
$TxtRouteCdn      = S @(0x041C,0x0430,0x0440,0x0448,0x0440,0x0443,0x0442,0x0020,0x043A,0x0020,0x0072,0x0062,0x0078,0x0063,0x0064,0x006E,0x002E,0x0063,0x006F,0x006D)
$TxtSplitWarn     = S @(0x041E,0x0431,0x043D,0x0430,0x0440,0x0443,0x0436,0x0435,0x043D,0x0020,0x0073,0x0070,0x006C,0x0069,0x0074,0x0020,0x0074,0x0075,0x006E,0x006E,0x0065,0x006C,0x0069,0x006E,0x0067,0x0020,0x0028,0x0440,0x0430,0x0437,0x043D,0x044B,0x0435,0x0020,0x0438,0x043D,0x0442,0x0435,0x0440,0x0444,0x0435,0x0439,0x0441,0x044B,0x0029,0x002E,0x0020,0x0418,0x0437,0x043C,0x0435,0x043D,0x0435,0x043D,0x0438,0x044F,0x0020,0x043D,0x0435,0x0020,0x0432,0x043D,0x043E,0x0441,0x044F,0x0442,0x0441,0x044F,0x002E)
$TxtVpnTip1       = S @(0x0031,0x002E,0x0020,0x0412,0x043A,0x043B,0x044E,0x0447,0x0438,0x0442,0x0435,0x0020,0x0046,0x0075,0x006C,0x006C,0x0020,0x0054,0x0075,0x006E,0x006E,0x0065,0x006C,0x0020,0x0432,0x0020,0x0056,0x0050,0x004E,0x002E)
$TxtVpnTip2       = S @(0x0032,0x002E,0x0020,0x0414,0x043E,0x0431,0x0430,0x0432,0x044C,0x0442,0x0435,0x0020,0x0432,0x0020,0x043F,0x0440,0x0430,0x0432,0x0438,0x043B,0x0430,0x0020,0x002A,0x002E,0x0072,0x006F,0x0062,0x006C,0x006F,0x0078,0x002E,0x0063,0x006F,0x006D,0x0020,0x0438,0x0020,0x002A,0x002E,0x0072,0x0062,0x0078,0x0063,0x0064,0x006E,0x002E,0x0063,0x006F,0x006D,0x002E)
$TxtVpnTip3       = S @(0x0033,0x002E,0x0020,0x041D,0x0430,0x043F,0x0440,0x0430,0x0432,0x044C,0x0442,0x0435,0x0020,0x0044,0x004E,0x0053,0x0020,0x0447,0x0435,0x0440,0x0435,0x0437,0x0020,0x0056,0x0050,0x004E,0x002D,0x0442,0x0443,0x043D,0x043D,0x0435,0x043B,0x044C,0x002E)
$TxtRouteOk       = S @(0x041C,0x0430,0x0440,0x0448,0x0440,0x0443,0x0442,0x044B,0x0020,0x0441,0x043E,0x0432,0x043F,0x0430,0x0434,0x0430,0x044E,0x0442,0x0020,0x043B,0x0438,0x0431,0x043E,0x0020,0x043D,0x0435,0x0020,0x043A,0x043E,0x043D,0x0444,0x043B,0x0438,0x043A,0x0442,0x0443,0x044E,0x0442,0x002E)
$TxtDiagDone      = S @(0x0420,0x0435,0x0436,0x0438,0x043C,0x0020,0x002D,0x0044,0x0069,0x0061,0x0067,0x006E,0x006F,0x0073,0x0065,0x004F,0x006E,0x006C,0x0079,0x003A,0x0020,0x0438,0x0437,0x043C,0x0435,0x043D,0x0435,0x043D,0x0438,0x044F,0x0020,0x043D,0x0435,0x0020,0x0432,0x043D,0x043E,0x0441,0x0438,0x043B,0x0438,0x0441,0x044C,0x002E)
$TxtFixNotNeeded  = S @(0x041F,0x043E,0x0447,0x0438,0x043D,0x043A,0x0430,0x0020,0x043D,0x0435,0x0020,0x0442,0x0440,0x0435,0x0431,0x0443,0x0435,0x0442,0x0441,0x044F,0x0020,0x002D,0x0020,0x0440,0x0435,0x0437,0x043E,0x043B,0x0432,0x0020,0x0438,0x0020,0x0437,0x0430,0x0433,0x0440,0x0443,0x0437,0x043A,0x0430,0x0020,0x0432,0x0020,0x043D,0x043E,0x0440,0x043C,0x0435,0x002E)
$TxtStep7         = S @(0x0037,0x002E,0x0020,0x041F,0x043E,0x0434,0x0431,0x043E,0x0440,0x0020,0x0044,0x004E,0x0053,0x0020,0x043F,0x043E,0x0020,0x0437,0x0430,0x0434,0x0435,0x0440,0x0436,0x043A,0x0435,0x0020,0x0434,0x043E,0x0020,0x0043,0x0044,0x004E,0x002D,0x0443,0x0437,0x043B,0x0430)
$TxtNoCdnAnswer   = S @(0x0423,0x0437,0x0435,0x043B,0x0020,0x0043,0x0044,0x004E,0x0020,0x043D,0x0435,0x0020,0x043E,0x0442,0x0432,0x0435,0x0442,0x0438,0x043B)
$TxtCdnLatency    = S @(0x0417,0x0430,0x0434,0x0435,0x0440,0x0436,0x043A,0x0430,0x0020,0x0434,0x043E,0x0020,0x0043,0x0044,0x004E)
$TxtNoWinner      = S @(0x041D,0x0435,0x0020,0x0443,0x0434,0x0430,0x043B,0x043E,0x0441,0x044C,0x0020,0x043F,0x043E,0x0434,0x043E,0x0431,0x0440,0x0430,0x0442,0x044C,0x0020,0x0440,0x0430,0x0431,0x043E,0x0447,0x0438,0x0439,0x0020,0x0044,0x004E,0x0053,0x002E)
$TxtSelected      = S @(0x0412,0x044B,0x0431,0x0440,0x0430,0x043D)
$TxtBestNode      = S @(0x0443,0x0437,0x0435,0x043B,0x0020,0x0043,0x0044,0x004E)
$TxtStep8         = S @(0x0038,0x002E,0x0020,0x041F,0x0440,0x0438,0x043C,0x0435,0x043D,0x0435,0x043D,0x0438,0x0435,0x0020,0x043D,0x0430,0x0441,0x0442,0x0440,0x043E,0x0435,0x043A,0x0020,0x0044,0x004E,0x0053)
$TxtConfirmPrompt = S @(0x041F,0x0440,0x0438,0x043C,0x0435,0x043D,0x0438,0x0442,0x044C,0x0020,0x0044,0x004E,0x0053,0x0020)
$TxtCancelled     = S @(0x041E,0x043F,0x0435,0x0440,0x0430,0x0446,0x0438,0x044F,0x0020,0x043E,0x0442,0x043C,0x0435,0x043D,0x0435,0x043D,0x0430,0x002E)
$TxtDnsUpdated    = S @(0x041E,0x0431,0x043D,0x043E,0x0432,0x043B,0x0451,0x043D,0x0020,0x0044,0x004E,0x0053,0x0020,0x0434,0x043B,0x044F)
$TxtDnsUpdateErr  = S @(0x041E,0x0448,0x0438,0x0431,0x043A,0x0430,0x0020,0x0438,0x0437,0x043C,0x0435,0x043D,0x0435,0x043D,0x0438,0x044F,0x0020,0x0044,0x004E,0x0053,0x0020,0x0434,0x043B,0x044F)
$TxtStep9         = S @(0x0039,0x002E,0x0020,0x041F,0x043E,0x0432,0x0442,0x043E,0x0440,0x043D,0x0430,0x044F,0x0020,0x043F,0x0440,0x043E,0x0432,0x0435,0x0440,0x043A,0x0430)
$TxtStillBroken   = S @(0x041A,0x0430,0x0440,0x0442,0x0438,0x043D,0x043A,0x0430,0x0020,0x0432,0x0441,0x0451,0x0020,0x0435,0x0449,0x0451,0x0020,0x043D,0x0435,0x0020,0x0437,0x0430,0x0433,0x0440,0x0443,0x0436,0x0430,0x0435,0x0442,0x0441,0x044F,0x002E)

$BackupDir    = 'C:\ProgramData\RobloxDnsFix'
$BackupFile   = Join-Path $BackupDir 'backup.json'
$TestHost     = 'tr.rbxcdn.com'
$TestImageUrl = 'https://tr.rbxcdn.com/30DAY-Avatar-49E15A6A52688081B7E4306584E6873A/150/150/Avatar/Png/noFilter'

$DnsCandidates = @(
    @{ Name = 'Quad9';      Primary = '9.9.9.9';      Secondary = '149.112.112.112' },
    @{ Name = 'Cloudflare'; Primary = '1.1.1.1';      Secondary = '1.0.0.1' },
    @{ Name = 'Google';     Primary = '8.8.8.8';      Secondary = '8.8.4.4' },
    @{ Name = 'AdGuard';    Primary = '94.140.14.14'; Secondary = '94.140.15.15' }
)

function Write-Banner {
    Write-Host ""
    Write-Host "  ____       _     _             ____  _   _ ____    _____ _     " -ForegroundColor Cyan
    Write-Host " |  _ \ ___ | |__ | | _____  __ |  _ \| \ | / ___|  |  ___(_)  __" -ForegroundColor Cyan
    Write-Host " | |_) / _ \| '_ \| |/ _ \ \/ / | | | |  \| \___ \  | |_  | | / /" -ForegroundColor Cyan
    Write-Host " |  _ < (_) | |_) | | (_) >  <  | |_| | |\  |___) | |  _| | |/ / " -ForegroundColor Cyan
    Write-Host " |_| \_\___/|_.__/|_|\___/_/\_\ |____/|_| \_|____/  |_|   |_|_/  " -ForegroundColor Cyan
    Write-Host "                  rbxcdn.com DNS & Route Fixer (Win 10/11)         " -ForegroundColor DarkCyan
    Write-Host ""
}

function Write-Ok([string]$Message)    { Write-Host "[OK]    $Message" -ForegroundColor Green }
function Write-Warn([string]$Message)  { Write-Host "[WARN]  $Message" -ForegroundColor Yellow }
function Write-Err([string]$Message)   { Write-Host "[ERROR] $Message" -ForegroundColor Red }
function Write-Step([string]$Title)    { Write-Host ""; Write-Host "--- $Title ---" -ForegroundColor White }

function Test-IsAdmin {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Ensure-Elevated {
    if (Test-IsAdmin) { return }

    Write-Warn $TxtNotAdmin
    $argList = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$PSCommandPath`"")
    if ($DiagnoseOnly) { $argList += '-DiagnoseOnly' }
    if ($Revert)       { $argList += '-Revert' }
    if ($Force)        { $argList += '-Force' }

    try {
        Start-Process -FilePath 'powershell.exe' -ArgumentList $argList -Verb RunAs -ErrorAction Stop | Out-Null
    }
    catch {
        Write-Err "$TxtElevFail : $($_.Exception.Message)"
        Read-Host $TxtPressEnter
        exit 1
    }
    exit 0
}

function Test-RequiredCommands {
    $required = @('Get-NetAdapter', 'Get-DnsClientServerAddress', 'Set-DnsClientServerAddress', 'Resolve-DnsName', 'Find-NetRoute')
    $missing = @()
    foreach ($cmd in $required) {
        if (-not (Get-Command -Name $cmd -ErrorAction SilentlyContinue)) {
            $missing += $cmd
        }
    }

    if ($missing.Count -gt 0) {
        Write-Err "$TxtMissingCmds : $($missing -join ', ')"
        Write-Err $TxtWin7Hint
        Read-Host $TxtPressEnter
        exit 1
    }
}

function Get-VpnAdaptersInfo {
    $vpnKeywords = @('wintun', 'tap', 'wireguard', 'tun')
    $adapters = Get-NetAdapter -ErrorAction SilentlyContinue
    $result = @()

    foreach ($adapter in $adapters) {
        $desc = ($adapter.InterfaceDescription + ' ' + $adapter.Name + ' ' + $adapter.DriverDescription).ToLower()
        $isVpn = $false
        foreach ($kw in $vpnKeywords) {
            if ($desc -match $kw) { $isVpn = $true; break }
        }
        if ($isVpn) {
            $result += [PSCustomObject]@{
                Name           = $adapter.Name
                InterfaceIndex = $adapter.ifIndex
                Status         = $adapter.Status
                Description    = $adapter.InterfaceDescription
            }
        }
    }
    return $result
}

function Get-SystemProxyInfo {
    $regPath = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings'
    if (-not (Test-Path $regPath)) {
        return [PSCustomObject]@{ Enabled = $false; Server = ''; AutoConfigUrl = '' }
    }
    $props = Get-ItemProperty -Path $regPath -ErrorAction SilentlyContinue
    return [PSCustomObject]@{
        Enabled       = ([int]$props.ProxyEnable -eq 1)
        Server        = [string]$props.ProxyServer
        AutoConfigUrl = [string]$props.AutoConfigURL
    }
}

function Test-HostsFileEntries {
    $hostsPath = Join-Path $env:SystemRoot 'System32\drivers\etc\hosts'
    $matches = @()
    if (Test-Path $hostsPath) {
        $lineNum = 0
        foreach ($line in Get-Content -Path $hostsPath -ErrorAction SilentlyContinue) {
            $lineNum++
            $trimmed = $line.Trim()
            if ([string]::IsNullOrWhiteSpace($trimmed) -or $trimmed.StartsWith('#')) { continue }
            if ($trimmed -match '(?i)(roblox|rbxcdn)') {
                $matches += [PSCustomObject]@{ LineNumber = $lineNum; Content = $trimmed }
            }
        }
    }
    return $matches
}

function Get-ActiveInterfacesWithDns {
    $activeAdapters = Get-NetAdapter -ErrorAction SilentlyContinue | Where-Object { $_.Status -eq 'Up' }
    $items = @()
    foreach ($adapter in $activeAdapters) {
        $dns4 = Get-DnsClientServerAddress -InterfaceIndex $adapter.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue
        $dns6 = Get-DnsClientServerAddress -InterfaceIndex $adapter.ifIndex -AddressFamily IPv6 -ErrorAction SilentlyContinue
        $items += [PSCustomObject]@{
            InterfaceIndex = $adapter.ifIndex
            Name           = $adapter.Name
            Description    = $adapter.InterfaceDescription
            IPv4Dns        = @($dns4.ServerAddresses)
            IPv6Dns        = @($dns6.ServerAddresses)
        }
    }
    return $items
}

function Test-HostResolution([string]$TargetHost, [string]$ServerIp = '') {
    try {
        $params = @{ Name = $TargetHost; Type = 'A'; ErrorAction = 'Stop' }
        if (-not [string]::IsNullOrWhiteSpace($ServerIp)) { $params['Server'] = $ServerIp }

        $sw = [System.Diagnostics.Stopwatch]::StartNew()
        $answers = Resolve-DnsName @params
        $sw.Stop()

        $ips = @($answers | Where-Object { $_.Type -eq 'A' -and $_.IPAddress } | Select-Object -ExpandProperty IPAddress -Unique)
        if ($ips.Count -gt 0) {
            return [PSCustomObject]@{
                Success   = $true
                Addresses = $ips
                ElapsedMs = [math]::Round($sw.Elapsed.TotalMilliseconds, 1)
                Error     = $null
            }
        }
        return [PSCustomObject]@{ Success = $false; Addresses = @(); ElapsedMs = [math]::Round($sw.Elapsed.TotalMilliseconds, 1); Error = $TxtNoRecords }
    }
    catch {
        return [PSCustomObject]@{ Success = $false; Addresses = @(); ElapsedMs = 0; Error = $_.Exception.Message }
    }
}

function Test-CdnImageDownload([string]$Url, [int]$TimeoutSec = 6) {
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    try {
        $resp = Invoke-RestMethod -Uri $Url -TimeoutSec $TimeoutSec -ErrorAction Stop
        $sw.Stop()
        $sizeBytes = 0
        if ($resp -is [byte[]]) { $sizeBytes = $resp.Length }
        elseif ($null -ne $resp) { $sizeBytes = ([string]$resp).Length }
        return [PSCustomObject]@{ Success = $true; ElapsedMs = [math]::Round($sw.Elapsed.TotalMilliseconds, 1); SizeBytes = $sizeBytes; Error = $null }
    }
    catch {
        $sw.Stop()
        return [PSCustomObject]@{ Success = $false; ElapsedMs = [math]::Round($sw.Elapsed.TotalMilliseconds, 1); SizeBytes = 0; Error = $_.Exception.Message }
    }
}

function Test-SplitTunneling {
    $routeRoblox = $null
    $routeCdn    = $null

    try {
        $ip1 = [System.Net.Dns]::GetHostAddresses('roblox.com') | Where-Object { $_.AddressFamily -eq 'InterNetwork' } | Select-Object -First 1 -ExpandProperty IPAddressToString
        if ($ip1) {
            $r1 = Find-NetRoute -RemoteIPAddress $ip1 -ErrorAction Stop | Select-Object -First 1
            if ($r1) { $routeRoblox = $r1.InterfaceAlias }
        }
    }
    catch {}

    try {
        $cdnIps = @([System.Net.Dns]::GetHostAddresses($TestHost) | Where-Object { $_.AddressFamily -eq 'InterNetwork' })
        if ($cdnIps.Count -gt 0) {
            $r2 = Find-NetRoute -RemoteIPAddress $cdnIps[0].IPAddressToString -ErrorAction Stop | Select-Object -First 1
            if ($r2) { $routeCdn = $r2.InterfaceAlias }
        }
    }
    catch {}

    $isSplit = ($routeRoblox -and $routeCdn -and ($routeRoblox -ne $routeCdn))
    return [PSCustomObject]@{
        RobloxInterface = if ($routeRoblox) { $routeRoblox } else { $TxtNotDetected }
        CdnInterface    = if ($routeCdn)    { $routeCdn }    else { $TxtNotDetected }
        IsSplitTunnel   = $isSplit
    }
}

function Measure-EdgeLatency([string]$IpAddress, [int]$TimeoutMs = 2000) {
    try {
        $ping = Test-Connection -ComputerName $IpAddress -Count 2 -ErrorAction Stop
        $avg = ($ping | Measure-Object -Property ResponseTime -Average).Average
        if ($null -ne $avg) { return [math]::Round([double]$avg, 1) }
    }
    catch {}

    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    $client = New-Object System.Net.Sockets.TcpClient
    try {
        $iar = $client.BeginConnect($IpAddress, 443, $null, $null)
        $ok = $iar.AsyncWaitHandle.WaitOne($TimeoutMs, $false)
        $sw.Stop()
        if (-not $ok) { return $null }
        $client.EndConnect($iar)
        return [math]::Round($sw.Elapsed.TotalMilliseconds, 1)
    }
    catch { return $null }
    finally { $client.Close() }
}

function Save-DnsBackup([array]$InterfaceList) {
    if (-not (Test-Path $BackupDir)) {
        New-Item -Path $BackupDir -ItemType Directory -Force | Out-Null
    }

    $regBase = 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces'
    $records = @()

    foreach ($iface in $InterfaceList) {
        $guid = (Get-NetAdapter -InterfaceIndex $iface.InterfaceIndex -ErrorAction SilentlyContinue).InterfaceGuid
        $regNameServer = $null
        if ($guid -and (Test-Path (Join-Path $regBase $guid))) {
            $regProps = Get-ItemProperty -Path (Join-Path $regBase $guid) -ErrorAction SilentlyContinue
            $regNameServer = $regProps.NameServer
        }

        $records += [PSCustomObject]@{
            InterfaceIndex = $iface.InterfaceIndex
            Name           = $iface.Name
            InterfaceGuid  = $guid
            IPv4Dns        = @($iface.IPv4Dns)
            IPv6Dns        = @($iface.IPv6Dns)
            RegNameServer  = $regNameServer
        }
    }

    $payload = [PSCustomObject]@{
        SavedAt    = (Get-Date).ToString('o')
        Interfaces = $records
    }
    $payload | ConvertTo-Json -Depth 4 | Set-Content -Path $BackupFile -Encoding UTF8
    Write-Ok "$TxtBackupSaved : $BackupFile"
}

function Invoke-RevertDns {
    Write-Step $TxtRevertTitle
    if (-not (Test-Path $BackupFile)) {
        Write-Err "$TxtNoBackup : $BackupFile"
        return
    }

    try { $backup = Get-Content -Path $BackupFile -Raw -Encoding UTF8 | ConvertFrom-Json }
    catch { Write-Err "$TxtReadBackupErr : $($_.Exception.Message)"; return }

    foreach ($rec in $backup.Interfaces) {
        $adapter = Get-NetAdapter -InterfaceIndex $rec.InterfaceIndex -ErrorAction SilentlyContinue
        if (-not $adapter) { $adapter = Get-NetAdapter -Name $rec.Name -ErrorAction SilentlyContinue }
        if (-not $adapter) { Write-Warn "$TxtIfaceMissing : $($rec.Name)"; continue }

        $savedIpv4 = @($rec.IPv4Dns | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
        $savedIpv6 = @($rec.IPv6Dns | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })

        try {
            if ($savedIpv4.Count -gt 0) {
                Set-DnsClientServerAddress -InterfaceIndex $adapter.ifIndex -ServerAddresses $savedIpv4 -ErrorAction Stop
                Write-Ok "$TxtRestoredDns ($($adapter.Name)): $($savedIpv4 -join ', ')"
            }
            else {
                Set-DnsClientServerAddress -InterfaceIndex $adapter.ifIndex -ResetServerAddresses -AddressFamily IPv4 -ErrorAction Stop
                Write-Ok "$TxtResetDhcp ($($adapter.Name))"
            }

            if ($savedIpv6.Count -gt 0) {
                Set-DnsClientServerAddress -InterfaceIndex $adapter.ifIndex -ServerAddresses $savedIpv6 -ErrorAction Stop
            }
        }
        catch {
            Write-Err "$TxtRevertErr ($($adapter.Name)): $($_.Exception.Message)"
        }
    }

    ipconfig /flushdns | Out-Null
    Write-Ok $TxtCacheFlushed
}

# Main flow
Write-Banner
Test-RequiredCommands

if ($Revert) {
    Ensure-Elevated
    Invoke-RevertDns
    Write-Host ""
    Read-Host $TxtPressEnter
    exit 0
}

Write-Step $TxtStep1
$vpnAdapters = @(Get-VpnAdaptersInfo)
if ($vpnAdapters.Count -gt 0) {
    foreach ($v in $vpnAdapters) {
        Write-Warn "$TxtVpnFound : $($v.Name) [$($v.Status)] - $($v.Description)"
    }
}
else { Write-Ok $TxtNoVpn }

$proxy = Get-SystemProxyInfo
if ($proxy.Enabled) { Write-Warn "$TxtProxyOn : $($proxy.Server) $($proxy.AutoConfigUrl)" }
else { Write-Ok $TxtProxyOff }

Write-Step $TxtStep2
$hostsHits = @(Test-HostsFileEntries)
if ($hostsHits.Count -gt 0) {
    Write-Warn $TxtHostsWarn
    foreach ($h in $hostsHits) {
        Write-Host "  $TxtHostsLine $($h.LineNumber): $($h.Content)" -ForegroundColor Yellow
    }
}
else { Write-Ok $TxtHostsOk }

Write-Step $TxtStep3
$activeIfaces = @(Get-ActiveInterfacesWithDns)
if ($activeIfaces.Count -eq 0) { Write-Err $TxtNoActiveIf }
else {
    foreach ($iface in $activeIfaces) {
        $v4Text = if ($iface.IPv4Dns.Count -gt 0) { $iface.IPv4Dns -join ', ' } else { $TxtDhcpDefault }
        $v6Text = if ($iface.IPv6Dns.Count -gt 0) { $iface.IPv6Dns -join ', ' } else { $TxtNotSet }
        Write-Host "  * $($iface.Name) ($($iface.Description))" -ForegroundColor Cyan
        Write-Host "      IPv4 DNS: $v4Text"
        Write-Host "      IPv6 DNS: $v6Text"
    }
}

Write-Step "$TxtStep4 ($TestHost)"
$currentResolve = Test-HostResolution -TargetHost $TestHost
if ($currentResolve.Success) {
    Write-Ok "$TxtResolveOk $($currentResolve.ElapsedMs) $TxtMs -> $($currentResolve.Addresses -join ', ')"
}
else { Write-Err "$TxtResolveFail : $($currentResolve.Error)" }

Write-Step $TxtStep5
$imgCheck = Test-CdnImageDownload -Url $TestImageUrl -TimeoutSec 6
if ($imgCheck.Success) {
    Write-Ok "$TxtImgOk $($imgCheck.ElapsedMs) $TxtMs ($($imgCheck.SizeBytes) $TxtBytes)"
}
else { Write-Err "$TxtImgFail : $($imgCheck.Error)" }

Write-Step $TxtStep6
$splitInfo = Test-SplitTunneling
Write-Host "  $TxtRouteRoblox : $($splitInfo.RobloxInterface)"
Write-Host "  $TxtRouteCdn    : $($splitInfo.CdnInterface)"

if ($splitInfo.IsSplitTunnel) {
    Write-Warn $TxtSplitWarn
    Write-Host "  $TxtVpnTip1" -ForegroundColor Yellow
    Write-Host "  $TxtVpnTip2" -ForegroundColor Yellow
    Write-Host "  $TxtVpnTip3" -ForegroundColor Yellow
    Write-Host ""
    Read-Host $TxtPressEnter
    exit 0
}
else { Write-Ok $TxtRouteOk }

if ($DiagnoseOnly) {
    Write-Host ""
    Write-Ok $TxtDiagDone
    Read-Host $TxtPressEnter
    exit 0
}

$needsFix = (-not $currentResolve.Success) -or (-not $imgCheck.Success)
if (-not $needsFix) {
    Write-Host ""
    Write-Ok $TxtFixNotNeeded
    Read-Host $TxtPressEnter
    exit 0
}

Write-Step $TxtStep7
$bestCandidate = $null
$bestScore = [double]::MaxValue

foreach ($cand in $DnsCandidates) {
    $res = Test-HostResolution -TargetHost $TestHost -ServerIp $cand.Primary
    if (-not $res.Success) {
        Write-Warn "$($cand.Name) ($($cand.Primary)): $($res.Error)"
        continue
    }

    $cdnIp = $res.Addresses[0]
    $edgeRtt = Measure-EdgeLatency -IpAddress $cdnIp -TimeoutMs 2000
    if ($null -eq $edgeRtt) {
        Write-Warn "$($cand.Name) ($($cand.Primary)) -> CDN $cdnIp | DNS $($res.ElapsedMs) $TxtMs | $TxtNoCdnAnswer"
        continue
    }

    $score = $edgeRtt + ($res.ElapsedMs * 0.15)
    Write-Host "  * $($cand.Name) ($($cand.Primary)) -> CDN $cdnIp | DNS $($res.ElapsedMs) $TxtMs | $TxtCdnLatency $edgeRtt $TxtMs" -ForegroundColor Cyan

    if ($score -lt $bestScore) {
        $bestScore = $score
        $bestCandidate = [PSCustomObject]@{
            Name      = $cand.Name
            Primary   = $cand.Primary
            Secondary = $cand.Secondary
            CdnIp     = $cdnIp
            DnsMs     = $res.ElapsedMs
            EdgeMs    = $edgeRtt
        }
    }
}

if ($null -eq $bestCandidate) {
    Write-Err $TxtNoWinner
    Write-Host ""
    Read-Host $TxtPressEnter
    exit 1
}

Write-Ok "$TxtSelected : $($bestCandidate.Name) ($($bestCandidate.Primary), $($bestCandidate.Secondary)) | $TxtBestNode $($bestCandidate.CdnIp) ($($bestCandidate.EdgeMs) $TxtMs)"

Write-Step $TxtStep8
Ensure-Elevated

$targetAdapters = @($activeIfaces | Where-Object {
    $desc = ($_.Name + ' ' + $_.Description).ToLower()
    $desc -notmatch '(wintun|tap|wireguard|virtual|hyper-v|wsl|loopback)'
})
if ($targetAdapters.Count -eq 0) { $targetAdapters = $activeIfaces }

$ifaceNames = ($targetAdapters | Select-Object -ExpandProperty Name) -join ', '
if (-not $Force) {
    $answer = Read-Host "$TxtConfirmPrompt $($bestCandidate.Primary) / $($bestCandidate.Secondary) [$ifaceNames]? (Y/N)"
    if ($answer -notmatch '^(d|da|y|yes)$') {
        Write-Warn $TxtCancelled
        Read-Host $TxtPressEnter
        exit 0
    }
}

Save-DnsBackup -InterfaceList $targetAdapters

foreach ($t in $targetAdapters) {
    try {
        Set-DnsClientServerAddress -InterfaceIndex $t.InterfaceIndex -ServerAddresses @($bestCandidate.Primary, $bestCandidate.Secondary) -ErrorAction Stop
        Write-Ok "$TxtDnsUpdated $($t.Name) -> $($bestCandidate.Primary), $($bestCandidate.Secondary)"
    }
    catch {
        Write-Err "$TxtDnsUpdateErr $($t.Name): $($_.Exception.Message)"
    }
}

ipconfig /flushdns | Out-Null
Write-Ok $TxtCacheFlushed

Write-Step $TxtStep9
$afterResolve = Test-HostResolution -TargetHost $TestHost
$afterImg     = Test-CdnImageDownload -Url $TestImageUrl -TimeoutSec 6

if ($afterResolve.Success) {
    Write-Ok "$TxtResolveOk $($afterResolve.ElapsedMs) $TxtMs -> $($afterResolve.Addresses -join ', ')"
}
else { Write-Err "$TxtResolveFail : $($afterResolve.Error)" }

if ($afterImg.Success) {
    Write-Ok "$TxtImgOk $($afterImg.ElapsedMs) $TxtMs ($($afterImg.SizeBytes) $TxtBytes)"
}
else { Write-Warn $TxtStillBroken }

Write-Host ""
Read-Host $TxtPressEnter