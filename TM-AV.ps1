Write-Host "============Trend Micro AV Pattern Updates============" -ForegroundColor DarkGreen

#Storing Local Machine registry path
$Tmpath = "HKLM:SOFTWARE\WOW6432Node\TrendMicro\PC-cillinNTCorp\CurrentVersion\ScanOperationLog"
$Scanpath = "HKLM:SOFTWARE\WOW6432Node\TrendMicro\PC-cillinNTCorp\CurrentVersion\Prescheduled Scan Configuration"
$misc ="HKLM:\SOFTWARE\WOW6432Node\TrendMicro\PC-cillinNTCorp\CurrentVersion\Misc."
$update ="HKLM:SOFTWARE\WOW6432Node\TrendMicro\PC-cillinNTCorp\CurrentVersion\Manual Update"
$updateinfo= "HKLM:SOFTWARE\WOW6432Node\TrendMicro\PC-cillinNTCorp\CurrentVersion\UpdateInfo"

#creating a new variables to store & select names and datatypes
$misc1 = Get-ItemProperty -Path $misc -ErrorAction SilentlyContinue
$info = Get-ItemProperty -Path $Tmpath
$info2 = Get-ItemProperty -Path $updateinfo

#Changing Date format from Unix to Local
$Lastupdated = $info2.LastUpdate
$Unixformat4 = [DateTimeOffset]::FromUnixTimeSeconds($Lastupdated).LocalDateTime

#To change date to string type
$Last_updated = $misc1.PatternDate
$formatdate =  [datetime]::ParseExact($Last_updated, "yyyyMMdd", $null).ToString("yyyy/MM/dd")

#Output
Write-Host "Login User ="$misc1.'LogonUserAccount' -ForegroundColor Blue
Write-Host "Login user Dname ="$misc1.'LogonUserDistinguishedName' -ForegroundColor Cyan
Write-Host "Login user principal name ="$misc1.'LogonUserPrincipalName' -ForegroundColor DarkBlue
Write-Host "Login User SID ="$misc1.'LogonUserSID' -ForegroundColor DarkCyan
Write-Host "Product Name ="$misc1.'ProductName' -ForegroundColor DarkGray
Write-Host "Product version ="$misc1.'ProgramVer' -ForegroundColor DarkGreen
Write-Host "Root Kit Version ="$misc1.'ROOTKIT-Ver' -ForegroundColor DarkMagenta
Write-Host "ComputerName  ="$info.'MachineName' -ForegroundColor DarkRed
Write-Host "Virus Scan Agent ="$info.'VsApiNT-Ver' "last-Updated ="$Unixformat4 -ForegroundColor DarkYellow
Write-Host "Spyware/Grayware Pattern  ="$info.'TSC-Ver' -ForegroundColor Gray 
Write-Host "Smart Scan Agent pattern  ="$info.'InternalNonCrcPatternVer' "Last-Updated ="$formatdate -ForegroundColor Green
#Write-Host "Last Infected Virus Name  ="$misc1.'LastInfectedVirusName' -ForegroundColor Magenta
#Write-Host "Last Infected File Name ="$misc1.'LastInfectedFileName' -ForegroundColor Red
#Write-Host "Last Infected Date ="$misc1.'LastInfectedDateTime' -ForegroundColor White
#Write-Host "Last Infected File Action Taken ="$misc1.'LastInfectedAction' -ForegroundColor Yellow

#True or False: Data fetch if it is true
$infectedfile = $misc1.LastInfectedFileName
$infectedvirusname = $misc1.LastInfectedVirusName
$infecteddate = $misc1.LastInfectedDateTime
$infectedfileaction = $misc1.LastInfectedAction

if (![string]::IsNullOrEmpty($infectedfile) -and 
    ![string]::IsNullOrEmpty($infectedvirusname) -and 
    ![string]::IsNullOrEmpty($infecteddate) -and 
    ![string]::IsNullOrEmpty($infectedfileaction)
    )
    {
    Write-Host "Last Infected File = $infectedfile" -ForegroundColor Red
    Write-Host "Last Infected Virus Name ="$infectedvirusname 
    Write-Host "Last Infected Date ="$infecteddate
    Write-Host "Infected File Action taken ="$infectedfileaction
}
else {
    Write-Host "Last Infected File = NA" -ForegroundColor Green
    Write-Host "Last Infected Virus Name = NA" -ForegroundColor Green
    Write-Host "Last Infected Date = NA" -ForegroundColor Green
    Write-Host "Infected File Action taken = NA" -ForegroundColor Green
}

#Multiple date format change:
if (Test-Path $Scanpath)
{
    $info1 = Get-ItemProperty -Path $Scanpath
    $Unixtime = $info1.LastScanStartTime
    $Unixtime1 = $info1.LastScanFinishTime
    $Unixtime3 = $info1.NextScanTime
   

    if($Unixtime -and $Unixtime1 -and $Unixtime3)
    {
        $Unixformat = [DateTimeOffset]::FromUnixTimeSeconds($Unixtime).LocalDateTime
        $Unixformat2 = [DateTimeOffset]::FromUnixTimeSeconds($Unixtime1).LocalDateTime
        $Unixformat3 = [DateTimeOffset]::FromUnixTimeSeconds($Unixtime3).LocalDateTime
        
    }
    else
    {
        Write-Host "Not Scanned"
    }
}  

if (Test-Path $update) 
{

    $manual_update = Get-ItemProperty -Path $update
    $starttimeUnix = $manual_update.StartTime
    $statusUnix = $manual_update.Status
    $TimeUnix = $manual_update.Time
    $ResultUnix = $manual_update.Result  
    $total = $manual_update.Total

if ($starttimeUnix,$statusUnix,$TimeUnix,$ResultUnix,$total)
{
       $Start_Time = [DateTimeOffset]::FromUnixTimeSeconds($starttimeUnix).LocalDateTime
       $Status = [DateTimeOffset]::FromUnixTimeSeconds($statusUnix).LocalDateTime
       $Time = [DateTimeOffset]::FromUnixTimeSeconds($TimeUnix).LocalDateTime
       $Result = [DateTimeOffset]::FromUnixTimeSeconds($ResultUnix).LocalDateTime
       $Total1 = [DateTimeOffset]::FromUnixTimeSeconds($total).LocalDateTime
}
else 
{
    "Not Updated Manually"
}
}

$scan_type = $info.ScanType
$dict = @{
           1= "Manual-Scan" 
           2= "Real-TimeScan" 
           3= "Scheduled-Scan"
        }
if ($dict.ContainsKey(($scan_type))){
    $scantype = $dict[$scan_type]
}
else {
    $scantype = "Null"
}

Write-Host "Scan Type ="$scantype -ForegroundColor DarkCyan
Write-Host "LastScanStarttime =" $Unixformat -ForegroundColor DarkGray
Write-Host "LastScanEndtime =" $Unixformat2  -ForegroundColor DarkMagenta
Write-Host "NextScantime =" $Unixformat3 -ForegroundColor DarkYellow
#Write-Host $Start_Time
#Write-Host $Status
#Write-Host $Time
#Write-Host $Result
#Write-Host $Total1
Write-Host  "=====================================================" -ForegroundColor DarkGray

#create Excel Data
$Maindata =[PSCustomObject]@{
    LoginUser = $misc1.'LogonUserAccount'
    Loginusername = $misc1.'LogonUserDistinguishedName'
    Userpricipalname = $misc1.'LogonUserPrincipalName'
    LoginSID = $misc1.'LogonUserSID'
    Productname = $misc1.'ProductName'
    Productversion = $misc1.'ProgramVer'
    Rootkitversion = $misc1.'ROOTKIT-Ver'
    Computername = $info.'MachineName'
    VirusScanAgent = $info.'VsApiNT-Ver'
    SpywareGraywarePattern = $info.'TSC-Ver'
    SmartScanAgentPatern = $info.'InternalNonCrcPatternVer'
    LastInfectedFile = $infectedfile
    LastInfectedVirus = $infectedvirusname 
    LastInfectedDate = $infecteddate
    InfectedFileAction = $infectedfileaction
    ScanType = $scantype
    LastScanStarttime = $Unixformat
    LastScanEndtime = $Unixformat2
    NextScantime = $Unixformat3
}
#save output to excel on specified location
$PCLocation = "D:Test2\AV-report.xlsx"
$Maindata | Export-Excel -Path $PCLocation -AutoSize

Write-Host "Excel saved to $PCLocation successfully" -ForegroundColor DarkGreen