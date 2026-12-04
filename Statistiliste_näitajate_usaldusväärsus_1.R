# 
# Statistiliste näitajate usaldusväärsuse kontrollimine
# 
# Kullo Raiend 20.08.2026
# 

# 1. Vajadusel paigalda ja laadi paketid
if (!require("tidyverse")) install.packages("tidyverse")
library(tidyverse)

if (!require("tsibble")) install.packages("tsibble")
if (!require("fable")) install.packages("fable")
if (!require("fable.prophet")) install.packages("fable.prophet")
if (!require("fabletools")) install.packages("fabletools")
if (!require("feasts")) install.packages("feasts")
if (!require("ggtime")) install.packages("ggtime")

library(tsibble)
library(fable)
library(fable.prophet)
library(fabletools)
library(feasts)
# tidyverts ökosüsteemi uuenduses (alates fabletools versioonist 0.6.0) eraldati kõik aegridade ja prognooside 
# visualiseerimisfunktsioonid eraldi uude spetsiaalsesse paketti nimega ggtime.
library(ggtime)    # <-- Uus pakett kõigi autoplot() ja graafikufunktsioonide jaoks 

# Kontrolli, kas pakett on installitud (ja vajadusel installi), kuid ilma laadimata ja sidumata.
# Kasuta funktsioone läbi zoo:: nimeruumi ilma teisi pakette varjutamata
if (!requireNamespace("zoo", quietly = TRUE)) {
  install.packages("zoo")
}
# library(zoo) # vaja funktsiooni zoo::na.approx() Arvutab puuduvate (NA) väärtuste asemele lineaarse interpoleerimise teel vaheväärtused
# Jäta library(zoo) ära ja kirjuta koodis lihtsalt zoo::na.approx(), sest zoo varjutab (masks) näiteks tsibble::index() ja base::as.Date() funktsioonid

if (!require("openxlsx")) install.packages("openxlsx")
library(openxlsx)

# Loe andmekuup
# Eelda, et andmekuup on laaditud .csv faili

# Faili nimi ----

# PA111: KESKMINE BRUTOKUUPALK, MEDIAAN, DETSIILID JA TÖÖTAJATE ARV TEGEVUSALARÜHMA (EMTAK 2008) JÄRGI (KVARTALID)
failinimi <- "PA111_20261201-105038.csv"

# PA112: KESKMINE BRUTOTUNNIPALK TEGEVUSALARÜHMA JÄRGI (KVARTALID)
failinimi <- "PA112_20260903-084926.csv"

# PA113: KESKMINE BRUTOKUUPALK JA MEDIAAN TEGEVUSALA (EMTAK 2008) JÄRGI (KVARTALID)
failinimi <- "PA113_20261201-121439.csv"

# PA115: KESKMINE BRUTOKUUPALK, MEDIAAN JA TÖÖTAJATE ARV MAJANDUSÜKSUSE OMANIKU LIIGI JÄRGI (KVARTALID)
failinimi <- "PA115_20261201-134509.csv"

# PA117: KESKMINE BRUTOKUUPALK, MEDIAAN JA TÖÖTAJATE ARV HALDUSÜKSUSE JÄRGI (KVARTALID)
failinimi <- "PA117_20261201-140330.csv"

# PA118: KESKMINE BRUTOTUNNIPALK MAAKONNA JÄRGI (KVARTALID)
failinimi <- "PA118_20260903-091907.csv"

# PA119: KESKMINE BRUTOKUUPALK, MEDIAAN JA TÖÖTAJATE ARV MAAKONNA JÄRGI (KUUD)
failinimi <- "PA119_20261201-141458.csv"

# PA121: KESKMINE BRUTOKUUPALK, MEDIAAN JA TÖÖTAJATE ARV TEGEVUSALARÜHMA (EMTAK 2008) JÄRGI (KUUD)
failinimi <- "PA121_20261201-142654.csv"

# EH0014: EHITUSMAHUINDEKS
failinimi <- "EH0014_20261126-105959.csv"

# EH0012: EHITUSTÖÖD
failinimi <- "EH0012_20261126-110626.csv"

# EM041: ETTEVÕTETE MAJANDUSNÄITAJAD
failinimi <- "EM041_20261130-205423.csv"

# IA002: TARBIJAHINNAINDEKS
failinimi <- "IA002_20261106-083828.csv"

# IA06: EKSPORDIHINNAINDEKS
failinimi <- "IA06_20261120-094728.csv"

# IA08: IMPORDIHINNAINDEKS
failinimi <- "IA08_20261120-095039.csv"

# IA028: ELUASEME HINNAINDEKS
failinimi <- "IA028_20260923-223536.csv"

# IA039: TÖÖSTUSTOODANGU TOOTJAHINNAINDEKS
failinimi <- "IA039_20261120-095241.csv"

# IA40: TEENUSTE TOOTJAHINNAINDEKS
failinimi <- "IA40_20261116-094323.csv"

# IA045: EKSPORDI- JA IMPORDIHINNAINDEKS
failinimi <- "IA045_20261120-095800.csv"

# IA0230: TARBIJAHINDADE HARMONEERITUD INDEKS
failinimi <- "IA0230_20261201-144819.csv"

# IA0250: KONSTANTSE MAKSUMÄÄRAGA TARBIJAHINDADE HARMONEERITUD INDEKS, 
failinimi <- "IA0250_20261117-130614.csv"

# IA0286: OMANIKU KASUTUSES OLEVA ELUASEME HINNAINDEKS
failinimi <- "IA0286_20260923-224021.csv"

# IA10: EHITUSHINNAINDEKS, 1997 = 100
failinimi <- "IA10_20261021-100528.csv"

# IA11: EHITUSHINNAINDEKS, 1994 = 100
failinimi <- "IA11_20261021-101339.csv"

# IA13: REMONDI- JA REKONSTRUEERIMISTÖÖDE HINNAINDEKS, 1997 = 100 |
failinimi <- "IA13_20261021-101952.csv"

# IA14: REMONDI- JA REKONSTRUEERIMISTÖÖDE HINNAINDEKS, 1997 = 100
failinimi <- "IA14_20261021-102248.csv"

# IA1472: PÕLLUMAJANDUSSAADUSTE TOOTJAHINNAINDEKS
failinimi <- "IA1472_20261026-095617.csv"

# IA1492: PÕLLUMAJANDUSSAADUSTE TOOTMISE VAHENDITE OSTUHINNAINDEKS
failinimi <- "IA1492_20261026-095059.csv"

# ER033: REGISTREERITUD JA PANKROTISTUNUD ETTEVÕTTED
failinimi <- "ER033_20261109-093546.csv"

# RR10: VALITSEMISSEKTORI FINANTSKONTO 
failinimi <- "RR10_20260923-154021.csv"

# RR024: RIIGIEELARVESSE LAEKUNUD MAKSUD (KVARTALID)
failinimi<- "RR024_20261118-103817.csv"

# RR025: KOHALIKESSE EELARVETESSE LAEKUNUD MAKSUD
failinimi <- "RR025_20261118-104651.csv"

# RR026: RIIKLIKE JA KOHALIKE MAKSUDE LAEKUMINE
failinimi <- "RR026_20261118-105127.csv"

# RR027: RIIGIEELARVESSE LAEKUNUD MAKSUD (KUUD)
failinimi <- "RR027_20261120-100944.csv"

# RR055: VALITSEMISSEKTORI TULUD JA KULUD
failinimi <- "RR055_20260923-164821.csv"

# RR057: VALITSEMISSEKTORI KONSOLIDEERITUD TULUD JA KULUD
failinimi <- "RR057_20260923-152940.csv"

# RR0575: VALITSEMISSEKTORI RAHALISED SOTSIAALTOETUSED 
failinimi <- "RR0575_20260923-161812.csv"

# RR059: VALITSEMISSEKTORI KONSOLIDEERITUD VÕLG
failinimi <- "RR059_20260923-153502.csv"

# RR060: VALITSEMISSEKTORI KONSOLIDEERITUD VÕLA NÄITAJAD NIMIVÄÄRTUSES 
failinimi <- "RR060_20260923-163221.csv"

# RRI05: ELUKINDLUSTUS LIIGI JA KINDLUSTUSANDJA JÄRGI (KUUD)
failinimi <- "RRI05_20261125-090634.csv"

# RRI07: KAHJUKINDLUSTUS LIIGI JA KINDLUSTUSANDJA JÄRGI (KUUD)
failinimi <- "RRI07_20261125-094217.csv"

# TS54: RIIGISISENE JA RAHVUSVAHELINE KAUBAVEDU MAANTEEL
failinimi <- "TS54_20261130-204735.csv"

# TS154: RAHVUSVAHELINE LAEVALIIKLUS SADAMATE KAUDU 
failinimi <- "TS154_20260923-144547.csv"

# RR0295: MAKSUD JA SOTSIAALMAKSED RAHVAMAJANDUSE ARVEPIDAMISES
failinimi <- "RR0295_20260923-163916.csv"

# TS180: KAUBAVEDU SADAMATE KAUDU
failinimi <- "TS180_20260923-121038.csv"

# TS1420: SÕITJATE- JA KAUBAVEDU RAUDTEEL
failinimi <- "TS1423_20261027-082117.csv"

# RR026: RIIKLIKE JA KOHALIKE MAKSUDE LAEKUMINE
failinimi <- "RR026_20260830-173043.csv"

# RR022: RIIKLIKE JA KOHALIKE MAKSUDE LAEKUMINE | Aasta
failinimi <- "RR022_20260830-192319.csv"

# KE20: ELEKTRIENERGIA JA SOOJUSE TOOTMINE NING TOODANGUINDEKS
failinimi <- "KE20_20261030-104822.csv"

# KE21: ELEKTRIENERGIA TOOTMINE, IMPORT, EKSPORT JA MÜÜK
failinimi <- "KE21_20261030-105635.csv"

# KE22: KÜTUSE TARBIMINE ENERGIA TOOTMISEKS JA LAOVAR
failinimi <- "KE22_20261030-110650.csv"

# KE23: VEDELKÜTUSE JA MAAGAASIGA VARUSTATUS (KUUD) 
failinimi <- "KE23_20261030-103842.csv"

# KE0230: ENERGIABILANSS |
failinimi <- "KE0230_20261102-104942.csv"

# KM0107: KAUBANDUSETTEVÕTETE TULUD, KULUD, KAUBANDUSLIK JUURDEHINDLUS
failinimi <- "KM0107_20260831-103028.csv"

# TS060: TRANSPORDIETTEVÕTETE TULUD
failinimi <- "TS060_20260830-202338.csv"

# RAA0024: SISEMAJANDUSE KOGUPRODUKT SISSETULEKUTE MEETODIL
failinimi <- "RAA0024_20260831-172237.csv"

# RR10: VALITSEMISSEKTORI FINANTSKONTO (ESA 2010) 
failinimi <- "RR10_20260901-112120.csv"

# RAA0061: SISEMAJANDUSE KOGUPRODUKT TARBIMISE MEETODIL (ESA 2010)
failinimi <- "RAA0061_20260831-173434.csv"

# KM020: KAUBANDUSETTEVÕTETE (V.A HULGIMÜÜK JA VAHENDUSKAUBANDUS) MÜÜGITULU JA MAHUINDEKS
failinimi <- "KM020_20261127-111324.csv"

# KM024: HULGIKAUBANDUSETTEVÕTETE MÜÜGITULU VÄÄRTUS- JA MAHUINDEKS 
failinimi <- "KM024_20261127-100740.csv"

# KM0104: KAUPADE JAEMÜÜK 
failinimi <- "KM0104_20260831-102022.csv"

# TE011: TEENUSTE MÜÜGI- JA MAHUINDEKSID
failinimi <- "TE011_20261030-111616.csv"

# TE0114: TEENINDUSETTEVÕTETE TULUD JA KULUD
failinimi <- "TE0114_20260901-142936.csv"

# VKK10: KAUPADE EKSPORT JA IMPORT | voog, kaup (KN), riik, näitaja ning kuu
failinimi <- "VKK10_20261109-090417.csv"

# VKK14: KAUPADE EKSPORT JA IMPORT
failinimi <- "VKK14_20261011-104300.csv"

# VKK24: KAUPADE EKSPORT JA IMPORT 
failinimi <- "VKK24_20261012-114720.csv"

# VKT18 Teenuse väärtus, miljonit eurot | voog, tegevusala, hõivatute arv ning aasta
failinimi <- "VKT18_20260921-130433.csv"

# VKT24 Teenuse väärtus, miljonit eurot | voog, partnertsoon, teenus (EBOPS) ning kvartal
failinimi <- "VKT24_20261202-125518.csv"

# TO031: TÖÖSTUSTOODETE TOOTMINE | Näitaja, Toode ning Vaatlusperiood
failinimi <- "TO031_20261204-110938.csv"

# TO043: TÖÖSTUSTOODANG | Näitaja, Tegevusala ning Vaatlusperiood
failinimi <- "TO043_20261204-105122.csv"

# TO0053: TÖÖSTUSTOODANGU MAHUINDEKS TEGEVUSALA (EMTAK 2008) JÄRGI (KUUD)
failinimi <- "TO0053_20261204-104128.csv"

# TO0083: TÖÖSTUSTOODANGU MÜÜGIINDEKS | Näitaja, Tegevusala, Korrigeerimine ning Vaatlusperiood
failinimi <- "TO0083_20261204-100619.csv"

# KE032: ELEKTRIJAAMADE VÕIMSUS
failinimi <- "KE032_20260907-104928.csv"

# KE033: ELEKTRIJAAMADE TOODANG JA ENERGIA TOOTMISEKS TARBITUD KÜTUS
failinimi <- "KE033_20260907-111046.csv"

# KE034: KOOSTOOTMISJAAMADE VÕIMSUS JA TOODANG
failinimi <- "KE034_20260907-130726.csv"

# PAV011: VABAD JA HÕIVATUD AMETIKOHAD NING TÖÖJÕU LIIKUMINE
failinimi <- "PAV011_20260908-101736.csv"

# PAT21: TÖÖJÕUKULUINDEKSID, 2020 = 100
failinimi <- "PAT21_20260908-105842.csv"

# SK153: KESKMINE PENSION JA VANADUSPENSION KUUS
failinimi <- "SK153_20261118-102302.csv"

# SK51: TÖÖTUSKINDLUSTUSHÜVITISE SAAJAD
failinimi <- "SK51_20261118-102844.csv"

# SKK01: SOTSIAALKAITSEKULUTUSED
failinimi <- "SKK01_20260910-105631.csv"

# SKK02: SOTSIAALHÜVITISED
failinimi <- "SKK02_20260910-110136.csv"

# TU51: ELANIKE ÖÖBIMISEGA SISE- JA VÄLISREISID 
failinimi <- "TU51_20261012-175918.csv"

# TU121: MAJUTATUD
failinimi <- "TU121_20260910-110743.csv"

# RRI05: ELUKINDLUSTUS LIIGI JA KINDLUSTUSANDJA JÄRGI (KUUD)
failinimi <- "RRI05_20260913-133807.csv"

# RRI07: KAHJUKINDLUSTUS LIIGI JA KINDLUSTUSANDJA JÄRGI (KUUD)
failinimi <- "RRI07_20260925-123222.csv"

# PM09: LOOMAD JA LINNUD
failinimi <- "PM09_20261110-090045.csv"

# PM10: LOOMAKASVATUSSAADUSTE TOODANG
failinimi <- "PM10_20261110-091102.csv"

# PM12: LOOMADE JA LINDUDE PRODUKTIIVSUS
failinimi <- "PM12_20261110-091920.csv"

# PM18: PIIMA KOKKUOST
failinimi <- "PM18_20261125-104214.csv"

# PM19: PIIMATOODETE TOOTMINE 
failinimi <- "PM19_20261125-104610.csv"

# PM190: TEGEVUSLOAGA LIHAKÄITLEMISETTEVÕTETES TAPETUD LOOMAD NING NEIST SAADUD LIHA
failinimi <- "PM190_20261030-102814.csv"

# PM192: VEISTE, SIGADE, LAMMASTE JA KITSEDE KOKKUOST
failinimi <- "PM192_20261030-100915.csv"

# PM54: PÕLLUMAJANDUSTOODANG, VAHETARBIMINE, LISANDVÄÄRTUS, KAPITALI KOGUMAHUTUS VASTAVA AASTA ALUSHINDADES JA PÕLLUMAJANDUSE TÖÖJÕUD
failinimi <- "PM54_20261002-130413.csv"

# PM55: PÕLLUMAJANDUSTOODANG, VAHETARBIMINE, LISANDVÄÄRTUS JA KAPITALI KOGUMAHUTUS EELMISE AASTA ALUSHINDADES
failinimi <- "PM55_20261002-130834.csv"

# PM59: KASUTATAVA PÕLLUMAJANDUSMAA HEKTARI MÜÜGI- JA RENDIHIND
failinimi <- "PM59_20261116-145025.csv"

# TS205: LENNULIIKLUS TALLINNA LENNUJAAMA KAUDU 
failinimi <- "TS205_20260925-144751.csv"

# TT065: REGISTREERITUD TÖÖTUD
failinimi <- "TT065_20261117-110536.csv"

# TT066: REGISTREERITUD TÖÖTUD | Aasta, Kuu, Piirkond/maakond ning Haridustase
failinimi <- "TT066_20260917-105657.csv"

# TT445: TÖÖTUD
failinimi <- "TT445_20261116-142314.csv"

# TT4660: TÖÖJÕUD, HÕIVATUD, TÖÖJÕUS OSALEMISE MÄÄR JA TÖÖHÕIVE MÄÄR
failinimi <- "TT4660_20261116-143302.csv"

# NH15: MADALA HARIDUSTASEMEGA NOORED 
failinimi <- "NH15_20260922-093854.csv"

# NH16: 18-26-AASTASED MADALA HARIDUSTASEMEGA NOORED SOO JA HALDUSÜKSUSE JÄRGI
failinimi <- "NH16_20260922-095517.csv"

# Loe .csv fail vastavalt faili kodeeringule ja puhasta veerunimed ja tekstiveerud 
# Excelile sobimatutest kontrollsümbolitest
loe_ja_puhasta_csv <- function(failinimi) {

  # Tuvasta faili kodeering (võtame kõrgeima tõenäosusega variandi)
  tuvastus <- guess_encoding(failinimi)
  kodeering <- if (nrow(tuvastus) > 0 && !is.na(tuvastus$encoding[1])) {
    tuvastus$encoding[1]
  } else {
    default_locale()$encoding # "UTF-8"
  }
  
  # Andmete lugemine tibble formaati
  # skip = 2 jätab esimesed 2 rida vahele, 3. rida võetakse päiseks
  data <- read_csv(
      file = failinimi,
      skip = 2,
      col_names = TRUE,
      na = c("", "NA", "..", ".", "-"), # Määrab puuduvaks väärtuseks (NA)
      locale = locale(
        encoding = kodeering,   # tagab faili kodeeringule vastava täpitähtede korrektse lugemise
        decimal_mark = "."),
      show_col_types = FALSE  # ära näita veergude tüüpi sõnumine
    )  
  
  # Puhasta veerunimed ja tekstiveerud Excelile sobimatutest kontrollsümbolitest
  names(data) <- iconv(names(data), from = "", to = "UTF-8", sub = "")
  names(data) <- str_remove_all(names(data), "[\\x00-\\x08\\x0B\\x0C\\x0E-\\x1F]")
  
  data <- data |> 
    mutate(
      across(
        where(is.character), 
        ~ {x <- iconv(.x, from = "", to = "UTF-8", sub = "")
           str_remove_all(x, "[\\x00-\\x08\\x0B\\x0C\\x0E-\\x1F]")
          }
      )
    )
  
  return(data)

} # end loe_ja_puhasta_csv()


# Teisenda Statistikaameti näitajate aruanne aegridadele sobivale pikale kujule
# Seeriate võtmemuutujad ning perioodi ja väärtuse muutujad.
# Perioodi muutuja on teisendatud aegridade tsibble formaadi indeksi moodustamise sobivaks ajaklassiks 
# (tsibble spetsiaalsed ajaklassid yearquarter, yearmonth, jne)
teisenda_aruanne_pikaks <- function(data) {
  
  data <- data |> 
    
    # Eemalda veerud, mis koosnevad eranditult ainult NA-dest (logi tüüpi veerud)
    # (kui soovid neid säilitada numbrilise NA-na, kasuta selle asemel: mutate(across(where(is.logical), as.numeric)))
    select(where(~ !all(is.na(.x)))) 
  
  # Veerunimed
  col_names <- names(data)
  
  kuude_nimed <- c("Jaanuar", "Veebruar", "Märts", "Aprill", "Mai", "Juuni", 
                   "Juuli", "August", "September", "Oktoober", "November", "Detsember")
  
  # Kuude lühikesed tähised
  short_months <- c("M01", "M02", "M03", "M04", "M05", "M06", "M07", "M08", "M09", "M10", "M11", "M12")
  
  kvartalite_nimed <- c("I kvartal", "II kvartal", "III kvartal", "IV kvartal")
  
  # Kvartalite lühikesed tähised
  short_quarters <- c("Q1", "Q2", "Q3", "Q4")
  
  # Määra, kuidas loetud andmeid tõlgendada
  
  if ("Aasta" %in% col_names) {
    
    # Leidub aasta veerg. Tegemist on Exceli failist laaditud näitajatega
    
    # Kas perioodi ühik on aasta
    # Kui periood on aasta, siis kuu, kvartali veerud puuduvad.
    # On vaid Aasta ja võtmeveerud
    pattern <- str_c(c("Kvartal", "Kuu", kuude_nimed, kvartalite_nimed), collapse = "|")
    if (setequal(col_names, setdiff(col_names, str_subset(col_names, pattern)))) {
      
      # Perioodi ühik on aasta
      data <- data |> 
        
        rename(Periood = Aasta) |> 
        
        mutate(
          Periood = as.integer(Periood)
        ) |> 
        
        # Pane aasta andmed pikka tabelisse juhuks kui on mitu näitajat
        pivot_longer(
          cols = where(is.numeric) & -c("Periood"), # võetakse kõik veerud v.a Periood
          names_to = "Lisadimensioon", # Näitajate veerupäiste koondveerg
          values_to = "value" # väärtuste veeru nimi
        )
      
      # Muuda seeriate võtmemuutuja (Peaks olema Näitaja)
      # ToDo
      col_names <- colnames(data)
      key_vars <- "Näitaja"
      key_vars <- col_names[!col_names %in% c("Periood", "value")]
      
    } else { 
      
      # Perioodi ühik ei ole aasta
    
      # Kas leidub ka eraldi kvartali või kuu veerg
      if (any(c("Kvartal", "Kuu") %in% col_names)) {
        
        # Leidub ka eraldi kvartali või kuu veerg
        
        # Millise perioodi ühiku (kvartal, kuu) veerg leidub
        per_unit_col <- intersect(c("Kvartal", "Kuu"), col_names)
        
        # Peale kvartal, kuu veergu on eraldi näitajate väärtuste veerud
        data <- data |> 
          
          # # Pane eraldi näitajate veerud pikka tabelisse
          pivot_longer(
            # Võta kõik arvulised veerud, va aasta
            cols = where(is.numeric) &  !Aasta,
            names_to = "Lisadimensioon",   # Eraldi näitejate koondveerg
            values_to = "value" # väärtuste veeru nimi
          ) |> 
          
          # Nimeta kvartali, kuu veerg ümber
          rename(Periood = !!per_unit_col)
        
        # Võtmemuutujad
        col_names <- colnames(data)
        key_vars <- col_names[!col_names %in% c("Aasta", "Periood", "value")]
        
      } else {
        
        # Perioodi ühik ei ole aasta ja ei leidu eraldi kvartali, kuu veergu
        # Perioodi väärtused on eraldi veergudes
        
        # Seeriate esialgsed võtmeveerud
        key_vars <- setdiff(col_names, c("Aasta", str_subset(col_names, pattern)))
        
        # Perioodide väärtuste muster
        pattern <- str_c(c(kuude_nimed, kvartalite_nimed), collapse = "|")
        
        # Perioodide väärtusi sisaldavad veerud 
        per_values <- col_names |> 
          # Veerud, mille nimi sisaldab perioodi väärtust
          str_subset(pattern) 
        
        # Kas leidub perioodide väärtusi sisaldavaid veerge
        if (length(per_values) > 0) {
          
          # Leidub perioodide väärtusi sisaldavaid veerge
          
          # Kas perioodide väärtusi sisaldavad veerud algavad perioodi väärtusega
          if (all(str_detect(per_values, paste0("^(", pattern, ")")))) {
            
            # Perioodide väärtusi sisaldavad veerud algavad perioodi väärtusega
            
            # Leia perioodi väärtusele järgnevad stringid perioodide veergudes
            not_period_spec <- per_values |> 
              str_remove_all(pattern) |> 
              str_trim() |> 
              # Jäta elemendid, mille pikkus on > 0, kus midagi on perioodi väärtuse järel
              str_subset(".+")
            
            # Kas perioodide väärtusi sisaldavates veerunimedes on selliseid, mis peale perioodi väärtuse spetsifitseerivad
            # mingi lisadimensiooni väärtused (ei ole vaid perioodi spetsifikatsioon)
            if (length(not_period_spec) > 0) {
              
              # perioodide väärtusi sisaldavates veerunimedes on selliseid, mis peale perioodi väärtuse spetsifitseerivad
              # mingi lisadimensiooni väärtused (ei ole vaid perioodi spetsifikatsioon)
              
              data <- data |> 
                
                # Pööra kõik ajaveerud pikka formaati
                # Eraldame veerunimest perioodi väärtuse ja lisavõtmemuuruja 
                # 
                pivot_longer(
                  cols = all_of(per_values),
                  names_to = c("Periood", "Lisadimensioon"),
                  # eralda 2 gruppi: perioodi väärtus ning kõik kuni lõpuni
                  names_pattern = paste0("^(", pattern, ")(.*)$"),
                  values_to = "value"
                ) |>
                
                # Puhasta lisatud muutujad igaks juhuks
                mutate(
                  Lisadimensioon = str_trim(Lisadimensioon), # eraldamisel jäi tühik ette
                  Periood = str_trim(Periood)
                )
              
              key_vars <- c(key_vars, "Lisadimensioon")
              
            } else {
              
              # Perioodide väärtusi sisaldavad veerunimed ei sisalda enam võtmemuutujate väärtusi (lihtsad perioodi väärtused)
              
              data <- data |> 
                
                # Teisenda kõik näitajate väärtuste veerud numbriks
                # csv-st lugemisel võivad numbritest tekkida chr tüüpi veerud
                mutate(
                  across(
                    all_of(per_values),
                    ~ parse_number(as.character(.), locale = locale(decimal_mark = "."))
                  )
                ) |> 
                
                # Pane pikka tabelisse
                pivot_longer(
                  cols = all_of(per_values),     # võetakse kõik perioodide väärtusi sisaldavad veerud
                  names_to = "Periood",    # veerupäiste (kvartalite) koondveerg
                  values_to = "value"      # väärtuste veeru nimi
                ) 
              
            } # end Perioodide väärtusi sisaldavad veerunimed ei sisalda enam võtmemuutujate väärtusi (lihtsad perioodi väärtused)
          
          } else {
            
            # Perioodide väärtusi sisaldavad veerud ei alga perioodi väärtusega.
            # Veerunimedes on kokku pandud kaks dimensiooni: võtmemuutuja väärtus ja perioodi väärtus
            # "Maanteetransport IV kvartal"
            
            data <- data |> 
              
              # Pööra kõik ajaveerud pikka formaati
              # Eraldame veerunimest lisavõtmemuuruja (kõik enne perioodi väärtust) ja perioodi 
              pivot_longer(
                cols = all_of(per_values),
                names_to = c("Lisadimensioon", "Periood"),
                # eralda 2 gruppi: kõik algusest ja tühik ning perioodi väärtus
                names_pattern = paste0("^(.*)\\s(", pattern, ")"),
                values_to = "value"
              ) |>
              
              # Puhasta lisatud muutujad igaks juhuks
              mutate(
                Lisadimensioon = str_trim(Lisadimensioon), # eraldamisel jäi tühik lõppu
                Periood = str_trim(Periood)
              )
            
            key_vars <- c(key_vars, "Lisadimensioon")
            
          } # end Perioodide väärtusi sisaldavad veerud ei alga perioodi väärtusega.
          
        } else {
          
          # Ei leidu perioodide väärtusi sisaldavaid veerge
          
          stop("Ei leidu perioodide väärtusi sisaldavaid veerge")
          
        } # end ei leidu perioodide väärtusi sisaldavaid veerge
        
              
    # ##ToDo! vanavariandi lõik Vist liine
    #     # Seeriate võtmemuutujad
    #     key_vars <- col_names[!col_names %in% c(kuude_nimed, "Aasta", kvartalite_nimed)]
    #     
    #     data <- data |> 
    #       
    #       # Teisenda kõik näitajate väärtuste veerud numbriks
    #       # csv-st lugemisel võivad numbritest tekkida chr tüüpi veerud
    #       mutate(
    #         across(
    #           -all_of(key_vars),
    #           ~ parse_number(as.character(.), locale = locale(decimal_mark = "."))
    #         )
    #       ) 
    #     
    #     data <- data |> 
    #       
    #       # Pane perioodide väärtuste veerud pikka tabelisse
    #       pivot_longer(
    #         cols = -all_of(c(key_vars, "Aasta")), # võetakse kõik veerud v.a nimetatud
    #         names_to = "Periood",   # veerupäiste (perioodide) koondveerg
    #         values_to = "value" # väärtuste veeru nimi
    #       )
        
      } # end Perioodi väärtused on eraldi veergudes
      
      # Teisenda perioodi tekst vastavalt perioodi ühikule
    
      # Unikaalsed perioodid
      unique_per <- unique(data$Periood)
      
      # Kas perioodid sisaldavad kuuude nimetusi
      if (all(unique_per %in% kuude_nimed)) {
        
        # Perioodi ühik on kuu
        data <- data |> 
          
          # Asenda perioodis kuunimed numbritega ja teisenda yearmonth objektiks 
          mutate(
            # Kuu numbrina
            Kuu_nr = match(Periood, kuude_nimed),
            # Aegrea jaoks tsibble formaat (nt "1998 Jan" / Year-Month indeks)
            # Periood = yearmonth(paste(Aasta, Kuu_nr, sep = "-"))
            Periood = make_yearmonth(year = Aasta, month = Kuu_nr)
          ) 
        
      } else {
      
        # Perioodid ei sisalda kuuude nimetusi
        
        # Kas perioodid sisaldavad kvartali nimetusi
        # if (all(str_detect(unique_per, "kvartal"))) {
        if (all(unique_per %in% kvartalite_nimed)) {  
          
          # unique_per %in%   kvartalite_nimed
          # 
          # match( unique_per, kvartalite_nimed)
          # 
          # 1:10 %in% c(1,3,5,9) 
          # c(1,3,5,9) %in% 1:10
          
          # Perioodi ühik on kvartal
          
          data <- data |> 
            
            # Teisenda tekst "IV kvartal" formaati "Q4" jne
            mutate(
              Periood = Periood |>
                str_replace("IV kvartal", "Q4") |>
                str_replace("III kvartal", "Q3") |>
                str_replace("II kvartal", "Q2") |>
                str_replace("I kvartal", "Q1") 
            ) |> 
            
            # pane aasta kvartalile ette ("2021 Q1") ja seejärel yearquarter klassiks
            mutate(
              Periood = str_c(Aasta, Periood, sep = " ") |> 
                # tsibble::yearquarter() automaatselt tunneb nüüd stringist kvartali
                # (nt "2021 Q1" muutub ajatempliks 2021 Q1)
                yearquarter()
            ) 
          
        } else {
          
          # Perioodi ühik ei ole aasta, kuu ega kvartal
          stop("Perioodi ühik ei ole aasta, kuu ega kvartal")
        }
      
      } #end Perioodid ei sisalda kuuude nimetusi
      
      # Jäta vajalikud muutujad
      data <- data |> 
        
        select(all_of(key_vars), Periood, value)
      
    } # end Perioodi ühik ei ole aasta
    
  } else {
    
    # Aasta veergu ei ole 
    # Tegemist on OPR-st laaditud näitajatega
    
    # Perioodide väärtusi sisaldavad veerud 
    per_values <- col_names |> 
      # Veerud, mille nimi sisaldab 4 numbrit (aasta)
      str_subset("\\d{4}") |> 
      # va veerud, mille nimes on mingi tähis, näiteks (EMTAK 2008), (ESA 2010 tehing) S.1313
      str_subset("\\(EMTAK|\\(ESA|S.131", negate = TRUE)
    
    # Kas leidub perioodide väärtusi sisaldavaid veerge
    if (length(per_values) > 0) {
      
      # Leidub perioodide väärtusi sisaldavaid veerge
    
      # Kas perioodide väärtusi sisaldavad veerud algavad 4 numbriga (aasta)
      if (all(str_detect(per_values, "^\\d{4}"))) {
        
        # Perioodide väärtusi sisaldavad veerud algavad 4 numbriga (aasta)
        
        # Leia aastatele järgnevad stringid perioodide veergudes
        after_years <- per_values |> 
          str_remove("\\d{4}") |> 
          str_trim() |> 
          # Jäta elemendid, mille pikkus on > 0, kus midagi on aasta järel
          str_subset(".+")
        
        # Moodusta muster kuude ja kvartalite jaoks "kuu nimetus|kvartal|Q1|Q2|Q3|Q4"
        pattern <-  c(kuude_nimed, short_months, kvartalite_nimed, "kvartal", short_quarters) |>  
          str_c(collapse = "|")
        
        # Leia aastatele järgnevates stringides (veergudes) veerud, millele aasta järel järgneb 
        # mingi muu tekst, mis ei ole aastat täpsustav periood (kuu, kvartal, ...)
        not_period_spec <- str_to_upper(after_years) |> 
          str_subset(str_to_upper(pattern), negate = TRUE)
        
        # Kas perioodide väärtusi sisaldavates veerunimedes on selliseid, mis peale aasta spetsifitseerivad
        # mingi lisadimensiooni väärtused (ei ole vaid perioodi spetsifikatsioon)
        if (length(not_period_spec) > 0) {
          
          # perioodide väärtusi sisaldavates veerunimedes on selliseid, mis peale aasta spetsifitseerivad
          # mingi lisadimensiooni väärtused (ei ole vaid perioodi spetsifikatsioon)
          
          # ToDo: Eelda, et veerunimes periood on ainult aasta täpsusega. Aasta väärtusele järgneb lisadimensiooni väärtus
          
          data <- data |> 
            
            # Pööra kõik ajaveerud pikka formaati
            # Eraldame veerunimest perioodi (aasta) ja lisavõtmemuuruja (kõik peale 4-kohalist aastat) 
            # 
            pivot_longer(
              cols = all_of(per_values),
              names_to = c("Periood", "Lisadimensioon"),
              # eralda 2 gruppi: 4 numbrit ning kõik kuni lõpuni
              names_pattern = "^(\\d{4})(.*)$",
              values_to = "value"
            ) |>
            
            # Puhasta lisatud muutujad igaks juhuks
            mutate(
              Lisadimensioon = str_trim(Lisadimensioon), # eraldamisel jäi tühik ette
              Periood = str_trim(Periood)
            )
          
        } else {
        
          # Perioodide väärtusi sisaldavad veerunimed ei sisalda enam võtmemuutujate väärtusi (lihtsad perioodi väärtused)
        
          data <- data |> 
            
            # Teisenda kõik näitajate väärtuste veerud numbriks
            # csv-st lugemisel võivad numbritest tekkida chr tüüpi veerud
            mutate(
              across(
                all_of(per_values),
                ~ parse_number(as.character(.), locale = locale(decimal_mark = "."))
              )
            ) |> 
            
            # Pane pikka tabelisse
            pivot_longer(
              cols = all_of(per_values),     # võetakse kõik perioodide väärtusi sisaldavad veerud
              names_to = "Periood",    # veerupäiste (kvartalite) koondveerg
              values_to = "value"      # väärtuste veeru nimi
            ) 
          
        } # end Perioodide väärtusi sisaldavad veerunimed ei sisalda enam võtmemuutujate väärtusi (lihtsad perioodi väärtused)
        
      } else {
        
        # Perioodide väärtusi sisaldavad veerud ei alga aasta 4 numbriga.
        # Veerunimedes on kokku pandud kaks dimensiooni: võtmemuutuja väärtus ja perioodi väärtus
        # "Maanteetransport 2020 IV kvartal"
        
        data <- data |> 
          
          # Pööra kõik ajaveerud pikka formaati
          # Eraldame veerunimest lisavõtmemuuruja (kõik enne 4-kohalist aastat) ja perioodi 
          pivot_longer(
            cols = all_of(per_values),
            names_to = c("Lisadimensioon", "Periood"),
            # eralda 2 gruppi: kõik algusest ja tühik ning 4 numbrit ja kõik kuni lõpuni
            # names_pattern = "^(.*)\\s(\\d{4}\\s.*)$",
            names_pattern = "^(.*)\\s(\\d{4}.*)$",
            values_to = "value"
          ) |>
          
          # Puhasta lisatud muutujad igaks juhuks
          mutate(
            Lisadimensioon = str_trim(Lisadimensioon), # eraldamisel jäi tühik lõppu
            Periood = str_trim(Periood)
          )
        
      } # end Perioodide väärtusi sisaldavad veerunimed ei sisalda enam võtmemuutujate väärtusi (lihtsad perioodi väärtused)
      
    } else {
      
      # Ei leidu perioodide väärtusi sisaldavaid veerge
      
      # Võimalikud perioodide väärtusi sisaldavad veerunimed
      # ToDo! Lisa siia võimalike perioodide väärtuste veerunimesid, kui neid peaks esinema
      fix_per_names <- str_c(c("Vaatlusperiood"), collapse = "|")
      
      # Perioodide väärtusi sisaldav veerg
      per_col <- str_subset(col_names, fix_per_names)
      
      # Kas leidub üks kindla nimega perioodide väärtuste veerg
      if (length(per_col) == 1) {

        # Leidub üks perioodide väärtuste veerg 
        
        data <- data |> 
          
          # Pane kõik arvulised veerud, va perioodide väärtusi sisaldav veerg, pikka tabelisse
          pivot_longer(
            cols = where(is.double) & -!!per_col[1],
            names_to = "Lisadimensioon", # arvuliste veergude koondveerg
            values_to = "value"      # väärtuste veeru nimi
          ) |> 
          
          rename(
            Periood = !!per_col[1]
          )

      } else {
        
        # Ei leidu ühte kindla nimega perioodide väärtuste veergu
        
        stop("Ei leidu ühte kindla nimega perioodide väärtuste veergu")
        
      }
      
    } # end Ei leidu perioodide väärtusi sisaldavaid veerge
    
    # Teisenda periood vastavalt perioodi ühikule
    
    # Unikaalsed perioodid
    unique_per <- unique(data$Periood)
    
    # Moodusta muster kuude jaoks "JAANUAR|DETSEMBER|M01...M12"
    pattern <-  str_to_upper(c(kuude_nimed, short_months)) |> 
      str_c(collapse = "|")
    
    # Kas perioodid sisaldavad kuuude nimetusi
    if (all(str_detect(str_to_upper(unique_per), pattern))) {
      
      # Perioodi ühik on kuu
      
      # Eestikeelsete kuunimede vastavus numbritele
      kuu_tabel <- c(
        "jaanuar"   = "01", "veebruar" = "02", "märts"    = "03", 
        "aprill"    = "04", "mai"      = "05", "juuni"    = "06",
        "juuli"     = "07", "august"   = "08", "september"= "09", 
        "oktoober"  = "10", "november" = "11", "detsember"= "12"
      )
      
      data <- data |> 
        
        # Asenda perioodis kuunimed numbritega ja teisenda yearmonth objektiks
        mutate(
          Periood = Periood |> 
            tolower() |> 
            str_replace_all(kuu_tabel) |> 
            yearmonth()
        )
      
    } else {
      
      # Perioodid ei sisalda kuuude nimetusi
      
      # Moodusta muster kvartalite jaoks "kvartal|Q1|Q2|Q3|Q4"
      pattern <-  c("kvartal", short_quarters) |>  str_c(collapse = "|")
      
      # Kas perioodid sisaldavad kvartali nimetusi
      if (all(str_detect(unique_per, pattern))) {
        
        data <- data |> 
      
          # Teisenda tekst "2021 I kvartal" formaati "2021 Q1" ja seejärel yearquarter klassiks
          mutate(
            Periood = Periood |>
              str_replace("IV kvartal", "Q4") |>
              str_replace("III kvartal", "Q3") |>
              str_replace("II kvartal", "Q2") |>
              str_replace("I kvartal", "Q1") |> 
              # tsibble::yearquarter() automaatselt tunneb nüüd stringist kvartali
              # (nt "2021 Q1" muutub ajatempliks 2021 Q1)
              yearquarter()
          ) 
        
      } else {
        
        # Perioodid ei sisalda kvartali nimetusi
        
        # Kas perioodid sisaldavad ainult aastaid
        if (all(str_detect(unique_per, "^\\s*\\d{4}\\s*$"))) {
          
          data <- data |>
            
            # Teisenda tekstilise aasta täisarvuks
            mutate(  
              Periood = as.integer(Periood)
            )
          
        } else {
          
          # Perioodid ei sisalda ka aastaid
          
          # Kas perioodid sisaldavad aastat
          stop("Tundmatu perioodi ühik")
          
        } # end Perioodid ei sisalda ka aastaid
        
      } # end Perioodid ei sisalda kvartali nimetusi
      
    } # end Perioodid ei sisalda kuuude nimetusi
      
    
  } # end Aasta veergu ei ole 
  
  # Eemalda perioodid, kus kõigi näitajate väärtused puuduvad
  # Näiteks, kui aasta ja lühem periood olid eraldi veergudes ja aasta ei ole lõppenud.
  data <- data |> 
    group_by(Periood) |> 
    filter(!all(is.na(value))) |> 
    ungroup()
  
  return(data)

} # end teisenda_aruanne_pikaks()


# Leia aegridade tsibble ts_data viimase perioodi usaldusväärsuse hinnangud
find_ts_reliability <- function(ts_data) {

  # Ajaindeksi veeru nimi
  time_var <- index_var(ts_data)
  
  ts_data <- ts_data |>
    # Jäta alles ainult need seeriad, kus 
    #   puuduvaid väärtusi on alla 3
    #   unikaalseid väärtusi vaid 1 (nt kõik on 0 või muu konstant)
    # ts_data on tsibble objekt, kus igal unikaalsel aegreal on oma võti
    # Funktsioon group_by_key() rühmitab andmed automaatselt kõigi tsibble võtmetunnuste järgi, ilma et peaks neid eraldi välja kirjutama.
    group_by_key() |>
    # Jäta alles seeriad, kus leidub vähemalt üks väärtus, mis EI ole NA ega 0
    filter(
      # Kuna tühja (ainult NA-dest koosneva) seeria puhul tagastab n_distinct(value, na.rm = TRUE) tulemuseks 0, 
      # viskab tingimus automaatselt välja nii täiesti tühjad, konstantsed (sh ainult nullidest koosnevad) kui ka liiga lühikesed seeriad.
      n_distinct(value, na.rm = TRUE) > 1, 
      sum(!is.na(value)) >= 3
    ) |> 
    ungroup()
  
  ts_data <- ts_data |> 
    # Vajadusel filtreeri välja NA-d, kui mõnel seerial on alguses/lõpus puuduvad väärtused
    # Filtreeritakse välja ka rea vahepealsed puuduvad väärtused.
    filter(!is.na(value)) |> 
    # Seerias vahepealsed puuduvad väärtused pane tagasi, et seerias ei oleks ajateljel tühje kohti
    fill_gaps()
  
  # Maksimaalne periood
  max_period <- max(ts_data[[time_var]], na.rm = TRUE)
  
  ts_data <- ts_data |> 
    # Uurime viimase perioodi väärtuste usaldusväärsust. Kui seeria viimase perioodi 
    # väärtus puudub, pole mõtet analüüsida.
    # Eemalda seeriad, millel viimase perioodi väärtus puudub
    group_by_key() |>
    filter(max(!!sym(time_var), na.rm = TRUE) == max_period) |> 
    # filter(max(Periood, na.rm = TRUE) == max_period) |> 
    ungroup()
  
  # Interpoleerime puuduvad väärtused. STL dekompositsioonil ei või olla puuduvaid, NA väärtusi
  # ToDo: Kas peaks interpoleerima ka ilma dekomponeerimata mudeli jaoks?
  
  # Interpoleerime ainult siis, kui veerus 'value' tegelikult leidub NA väärtusi
  # funktsioon interpolate() eeldab andmestikus vähemalt ühe NA väärtuse olemasolu. 
  # Kui üheski seerias puuduvaid väärtusi ei leidu (või kui konkreetse seeria sees NA-sid pole), 
  # jääb mudeli sisemine asendusstruktuur tühjaks ja tekib null mudel interpoleerimiseks, millega interpoleerimine ei saa hakkama.
  
  # Seeriad, kus NA väärtused puuduvad, jäta interpoleerimata. Seal pole midagi vaja teha.
  # Eralda õnnestunud ARIMA-mudelid NULL-mudelitest ja kasutada viimaste puhul varulahendust.
  
  # key variables
  kv <- key_vars(ts_data)
  
  # 1. Eralda seeriad, kus NA-sid üldse ei esine (neid pole vaja mudeldada)
  ts_complete <- ts_data |>
    group_by_key() |>
    filter(!anyNA(value)) |>
    ungroup()
  
  ts_missing <- ts_data |>
    group_by_key() |>
    filter(anyNA(value)) |>
    ungroup()
  
  if (nrow(ts_missing) > 0) {
    # 2. Sobita ARIMA ainult puuduvate väärtustega seeriatele
    fit_impute <- ts_missing |>
      model(arima_impute = ARIMA(value))
    
    # 3. Eralda õnnestunud mudelid ja NULL-mudelid
    fit_ok <- fit_impute |>
      filter(!map_lgl(arima_impute, is_null_model))
    
    keys_failed <- fit_impute |>
      filter(map_lgl(arima_impute, is_null_model)) |>
      as_tibble() |>
      select(all_of(kv))
    
    # 4. Interpoleeri õnnestunud seeriad ARIMA abil
    ts_arima_done <- if (nrow(fit_ok) > 0) {
      ts_ok_input <- ts_missing |>
        semi_join(as_tibble(fit_ok) |> select(all_of(kv)), by = kv)
      interpolate(fit_ok, ts_ok_input)
    } else {
      ts_missing[0, ]
    }
    
    # 5. Varulahendus NULL-mudelitele (lineaarne interpoleerimine + otste täitmine)
    ts_fallback_done <- if (nrow(keys_failed) > 0) {
      ts_missing |>
        semi_join(keys_failed, by = kv) |>
        group_by_key() |>
        mutate(
          # na.approx paketist zoo vajab vähemalt 2 mitte-NA väärtust, muidu viskab vea
          # Arvutab puuduvate (NA) väärtuste asemele lineaarse interpoleerimise teel vaheväärtused
          value = if (sum(!is.na(value)) >= 2) {
            zoo::na.approx(value, na.rm = FALSE)
          } else {
            value
          }
        ) |>
        fill(value, .direction = "downup") |>
        ungroup()
    } else {
      ts_missing[0, ]
    }
    
    # 6. Ühenda kõik osad tagasi üheks tsibble objektiks
    ts_data <- bind_rows(ts_complete, ts_arima_done, ts_fallback_done) |>
      arrange(across(all_of(c(kv, index_var(ts_data)))))
    
  } # end (nrow(ts_missing) > 0) leidus puuduvate väärtustega seeriaid
  
  # Eralda andmetest viimane periood, mille väärtusi tahame kontrollida
  ts_data_new <- ts_data |> 
    filter_index(as.character(max_period))
  
  # Eralda andmetest kõik eelnevad perioodid va viimane periood
  ts_data_old <- ts_data |> 
    filter_index(~ as.character(max_period - 1))
  
  # Leia eelmevatest perioodidest mudelid ja prognoosid
  
  # Leia mudelid ilma seeriaid dekomponeerimata
  # Mudelite sobitamine (ARIMA, ETS ja kombineeritud ansambel)
  # Tulemuseks on mable (model table), kus igal real on vastava seeria mudelid
  mudelid_auto <- ts_data_old |>
    
    model(
      # 1. Klassikaline ARIMA
      auto_arima = ARIMA(value),
  
      # 2. Eksponentsiaalne tasandamine (ETS)
      auto_ets = ETS(value) #,
  
      # 3. Tehisnärvivõrk (Neural Network Time Series Autoregression)
      # Kasutab viiteid sisenditena ühe peidetud kihiga etteandesüsteemis (feed-forward neural network)
      # NB! Vaikimisi parameetritega väga aeglane. Vaja tuunida!
      # nnetar = NNETAR(value),
  
      # 4. Prophet mudel (tükiti lineaarne trend ja Fourier sesoonsus)
      # Prophet otsib vaikimisi trendi murdepunkte (changepoints) kuni 25 erinevast kohast aegreas (vaikimisi parameeter n_changepoints = 25).
      # Määra mudeli definitsioonis n_changepoints väiksemaks (kvartaliandmetele sobib tavaliselt 3 kuni 8)
      # changepoint_n(n = 4) või n = 6: Hoiab ära liiga sagedase trendi suunamuutuse lühikeses ajaloos.
      # season(period = 4, type = "multiplicative"): Kvartaliandmetel tasub vajadusel määrata ka sesoonsuse tüüp (kui kõikumised kasvavad koos tasemega).
  
      # Paketis fable.prophet seadistatakse sesoonsus mudelivalemis funktsiooni season() abil. Kvartaliandmete puhul on baasperiood 4.
      # Funktsioon season() võimaldab määrata nii sesoonsuse kuju (aditiivne vs multiplikatiivne) kui ka Fourier' liikmete arvu ($K$).
      # Parameetri season() argumendid
      #  period: Sesoonne tsükkel. Kvartaliandmetel 4 (või "year"), kuupõhistel andmetel 12.
      #  type: "additive" (vaikimisi) – sesoonsed kõikumised on püsiva amplituudiga.
      #           Vali type = "additive", kui kõikumiste suurus püsib läbi aastate samas suurusjärgus sõltumata trendi tasemest.
      #        "multiplicative" – sesoonsed kõikumised kasvavad/kahanevad proportsionaalselt aegrea tasemega.
      #           Vali type = "multiplicative", kui graafikul on näha, et kvartalite kõikumiste laius (näiteks Q4 müügitipud) kasvab aasta-aastalt koos ettevõtte käibe või näitaja üldise kasvuga.
      #  order: Fourier' ridade arv ($K$), mis määrab sesoonse kõvera paindlikkuse. Kvartaliandmete ($period = 4$) puhul on maksimaalne mõistlik väärtus $order = 2
  
      # prophet = prophet(value ~ changepoint_n(n = 6)),
      # Prognoosis on vaid keskväärtus, ei ole dispersiooni. 
      # prophet = prophet(
      #   value ~ growth(n_changepoints = 6) + season(period = 4, order = 2, type = "multiplicative")
      # )
    ) |> 
    
    # Jäta välja NULL mudelid (mudeli leidmine ebaõnnestus)
    filter(!is_null_model(auto_arima) & !is_null_model(auto_ets)) 
  
  if (nrow(mudelid_auto) > 0) {
    
    # Mudeleid õnnestus leida
    mudelid_auto <- mudelid_auto |> 
    
      # Lisa mudelite kombinatsioonid
      mutate(
        # Ansambel A: Kõigi mudelite võrdselt kaalutud keskmine 
        # kombineeritud = (auto_arima + auto_ets + nnetar + prophet) / 4,
        auto_kombineeritud = (auto_arima + auto_ets) / 2 #,
    
        # Ansambel B: Kaalutud keskmine (nt suurem kaal stabiilsetel statistilistel mudelitel)
        # ansambel_kaaludega = (0.35 * auto_arima) + (0.35 * auto_ets) + (0.15 * nnetar) + (0.15 * prophet)
        # ansambel_kaaludega = (0.40 * auto_arima) + (0.40 * auto_ets) + (0.20 * prophet)
      )
    
    # Prognoosid järgmiseks 1 perioodiks 
    # Tulemuseks on fable (forecast table) koos jaotuste ja punktprognoosidega (.mean)
    fc_auto <- mudelid_auto |>
      
      forecast(h = 1) # 1 periood ette
    
    # end  Mudeleid õnnestus leida
  } else {
    
    # mudeleid ei õnnestunud leida, ennustusi ei ole
    fc_auto <- NULL
    
  }
  
  # Leia mudelid dekomponeeritud seeriatest
  mudelid_stl <- ts_data_old |>
    model(
      # A. Dekompositsioon + ARIMA
      dcomp_arima = decomposition_model(
        STL(value ~ trend() + season(window = "periodic")),
        ARIMA(season_adjust),
        SNAIVE(season_year)
      ),
      # B. Dekompositsioon + ETS
      dcomp_ets = decomposition_model(
        STL(value ~ trend() + season(window = "periodic")),
        ETS(season_adjust ~ season("N")),
        SNAIVE(season_year)
      )
    ) |>
    # Jäta välja NULL mudelid (mudeli leidmine ebaõnnestus)
    filter(!is_null_model(dcomp_arima) & !is_null_model(dcomp_ets))
  
  # # C. 50/50 Ansambel
  # mutate(
  #   # ensemble = (dcomp_arima + dcomp_ets) / 2 # ei tööta siin
  #   ensemble = combination_model(dcomp_arima, dcomp_ets, weights = c(0.5, 0.5)) # ei tööta siin
  # )
  
  # Viga tekib seetõttu, et combination_model() on loodud kasutamiseks funktsiooni model() sees mudelifunktsioonina, 
  # mitte mutate() sees juba sobitatud mudelitulpade peal. 
  # Samal ajal takistab decomposition_model() pesastatud ülesehitus selle otsest kombineerimist mable sees.
  
  # Kõige puhtam, lollikindlam ja ametlik fable töövoog selliste mudelite kombineerimiseks on teha ansambel prognoositulemuste (fable) tasemel.
  
  # Prognoosime mõlema mudeliga korraga ja liidame 50/50 ansambli otse prognoositabelisse:
  
  if (nrow(mudelid_stl) > 0) {
    
    # Mudeleid õnnestus leida
  
    # Koosta prognoosid dekomponeeritud mudelitest
    fc_decomp <- mudelid_stl |>
      forecast(h = 1)
    
    # Arvuta ansambel (50/50 kaalutud keskmine jaotustest) prognooside pealt.
    # Ei jookse kokku metaandmete vigadega: Hoiab ära build_mable() ja combination_model() sisemised konfliktid.
    
    # Käsitleb määramatust korrektselt: (value[1] + value[2]) / 2 ei arvuta mitte ainult punktprognoosi keskmist, 
    # vaid kombineerib ka prognoosi veavahemikud (prediction intervals).
    fc_ensemble <- fc_decomp |>
      # fc_decomp on fable (mis baseerub tsibble struktuuril) ning tsibble reeglite kohaselt ei tohi ajaindeksit (Periood) 
      # panna funktsiooni group_by() sisse tavalise rühmitustunnusena.
      
      # Selleks, et saaks vabalt rühmitada korraga võtmete ja indeksi (Periood) järgi, tuleb objekt enne summarise() 
      # tehet korraks vabastada tsibble piirangutest käsuga as_tibble(), teha keskmistamine ära ning 
      # seejärel vormistada see tagasi fable objektiks funktsiooniga as_fable().
      as_tibble() |>
      # Grupeeri automaatselt seeriate võtmete (nt Näitaja, Tegevusala) pluss ajaindeksi veeru järgi
      group_by(across(all_of(c(key_vars(ts_data), time_var)))) |>
      summarise(
        # Tehe ei liida kokku pelgalt keskväärtusi, vaid arvutab matemaatilise tehte kahe jaotusega:
        # Uus jaotus = 1/2 ARIMA + 1/2 ETS
        # Mõju prognoosile:Säilitab prognoosivea ja määramatuse: Uue jaotuse keskväärtus on mõlema mudeli keskmine, 
        # kuid sellel on ka reaalne hajuvus. (Var > 0).
        # Kuvab korrektsed usaldusvahemikud: Graafikul autoplot() tekivad ansamblile realistlikud 80% ja 95% prognoosikoridorid.
        # Kuna kasutada: Kui soovid korrektset prognoosimudelit, kus lisaks keskmisele ootusele soovid hinnata ka parimat/halvimat stsenaariumi ning riske.
        value = (value[1] + value[2]) / 2,   # liidab tõenäosusjaotused, annab edasi adekvaatse hinnangu tuleviku määramatusele.
        .mean = mean(.mean),
        .groups = "drop"
      ) |>
      mutate(.model = "dcmp_kombineeritud") |>
      as_fable(
        index = !!time_var, # Periood, 
        key = key_vars(ts_data), 
        response = "value", 
        distribution = value
      )
    
    # Pane prognoosid kokku
    fc_decomp <- bind_rows(fc_decomp, fc_ensemble)
    
    # end  Mudeleid õnnestus leida
  } else {
  
    # mudeleid ei õnnestunud leida, ennustusi ei ole
    fc_decomp <- NULL
    
  }
  
  # Ühenda mittedekomponeeritud seeriatest prognoosid ja kõik dekomponeeritud seeriate prognoosid üheks tabeliks  
  prognoosid <- bind_rows(fc_auto, fc_decomp)
    
  if (nrow(prognoosid) == 0)  {
      
      stop("find_ts_reliability: Ühtegi prognoosi ei õnnestubud leida")
      
    }
  
  # Testandmeteks on viimane periood, mille väärtusi tahame kontrollida
  # Arvuta testandmete põhjal täpsused ja vali igale seeriale parima täpsusega mudel
  # Veamõõdikuks MAE (Mean Absolute Error – Keskmine absoluutne viga)
  # Sisuliselt prognoosivea absoluutne suurus, kuna on üks testperiood
  # Vali madalaima MAE-ga mudel
  parimad_mudelid <- prognoosid |> 
    
    # Võrdleb 1-sammu prognoose ts_data tegelike vastava perioodi väärtustega ja 
    # arvutab igale mudelile ja seeriale veamõõdikud (sh MAE)
    accuracy(ts_data, measures = list(MAE = MAE)) |> 
    
    # Grupeeri automaatselt seeriate võtmete järgi (nt Näitaja, Tegevusala)
    group_by(across(all_of(key_vars(ts_data)))) |> 
    
    # Jäta alles vähima MAE-ga mudel
    slice_min(MAE, n = 1, with_ties = FALSE) |>  
    
    ungroup()
  
  # Filtreeri prognoosid, jättes alles vaid parimad
  parimad_prognoosid <- prognoosid |> 
    semi_join(parimad_mudelid, by = key_vars(prognoosid))
  
  # Kasuta edaspidi iga seeria jaoks vaid parimat prognoosi
  prognoosid <- parimad_prognoosid
  
  # Arvuta 95% usaldusvahemikud
  prognoosid_vahemikega <- prognoosid |>
    hilo(level = 95) |>
    
    unpack_hilo(`95%`) |> # eraldab alumise (95%_lower) ja ülemise (95%_upper) piiri eraldi veergudeks
    
    rename(
      lower = `95%_lower`,
      upper = `95%_upper`
    )
  
  # print(prognoosid_vahemikega)
  
  # Võrdle prognoose ja tegelikku viimast perioodi
  
  # Tõenäosusega 5% (sabades kokku 5%, ühes sabas 2.5%)
  # qnorm(1 - 0.05 / 2) # Tulemus: 1.959964 (1.96 standardhälvet)
  
  # Tõenäosusega 50% (sabades kokku 50%, ühes sabas 25%)
  # qnorm(1 - 0.50 / 2) # Tulemus: 0.6744898 (~0.674 standardhälvet)
  
  # Pane viimase perioodi andmed ja prognoosid kokku ühte tabelisse
  # ts_comp <- prognoosid_vahemikega |>
  #   # as_tibble() |>
  #   left_join(
  #     ts_data_new |>  rename(tegelik = value),
  #     by = c("Näitaja", "Tegevusala", time_var)
  #   )
  # Nii saame tsibble
  
  # ts_comp_2 <- ts_data_new |> 
  #   as_tibble() |> 
  #   left_join(
  #     prognoosid_vahemikega |>  rename(prognoos = value),
  #     by = c("Näitaja", "Tegevusala", time_var)
  #   )
  # Nii saame tibble
  
  ts_comp <- prognoosid_vahemikega |>
    # as_tibble() |>
    
    # Lisa tegelikud tulemused
    left_join(
      ts_data_new |>  rename(tegelik = value),
      by = c(key_vars(ts_data), time_var)
    ) |> 
    
    mutate(
      # Prognoosi standardhälve 
      prognoosi_sd = sqrt(distributional::variance(value)),
      
      # Normaaljaotuse variatsioonikordaja (Coefficient of Variation)
      # CV = standardhälve/keskväärtus protsentides
      cv_pct =  (prognoosi_sd / .mean) * 100,
      
      # Tegeliku väärtuse viga, hälve, kõrvalekalle, erinevus prognoosist
      viga = tegelik - .mean,
      
      # Kõrvalekalde suhe tegelikku väärtusesse protsentides
      viga_pct = (viga / tegelik) * 100,
      
      # Standardiseeritud prognoosiviga ehk z-skoor
      # standardized forecast error / z-score
      # Z-skoor (ehk standardskoor) on statistiline näitaja, mis näitab, mitme standardhälbe kaugusel konkreetne väärtus keskmisest asub.
      # Näitab, mitme prognoosi standardhälbe võrra erineb tegelik tulemus mudeli oodatud keskväärtusest, võttes arvesse mudeli enda ebakindlust sel konkreetsel ajaperioodil.
      z_skoor = viga / prognoosi_sd,
      
      # Hoiatused
      hoiatus_1 = case_when(
        # Viga > 3 * standardhälve
        abs(z_skoor) > 3    ~ "KRIITILINE ANOMAALIA: väljaspool 99,7% piiri",
        # Viga > 1.96 * standardhälve
        abs(z_skoor) > 1.96 ~ "OLULINE ANOMAALIA: väljaspool 95% piiri",
        # Viga > 1 * standardhälve
        abs(z_skoor) > 1    ~ "SUUR HÄLVE: väljaspool 68% piiri",
        # Viga > 0.674 * standardhälve
        abs(z_skoor) > 0.674 ~ "MÕÕDUKAS HÄLVE: väljaspool 50% piiri",
        # Normaalne
        TRUE ~ ""
      ),
      hoiatus_2 = if_else(abs(viga_pct) > 20, "HOIATUS: Suur suhteline viga (>20%)", ""),
      hoiatus_3 = if_else(abs(cv_pct) > 30, "HOIATUS: Suur hajuvus (>30%)", ""),
      
      # Ümarda
      across(
        c(.mean:viga_pct), ~ round(.x, digits = 2) #1)
      ),
      across(
        c(z_skoor), ~ round(.x, digits = 2)
      ) 
      
    ) 
  
  # Prognooside ja tegelike väärtuste võrdlus Excelisse salvestamiseks sobivasse vormingusse
  
  exceli_tabel <- ts_comp |> 
    
    # Eemalda spetsiaalse jaotuse veerg (value), et vältida Exceli vigu
    select(-value) |> 
    
    as_tibble() |> 
    
    mutate(
      # Teisenda perioodi formaat puhtaks tekstiks Exceli jaoks
      # Tegelikult ei ole vist vaja. 
      # write.xlsx oskab ise teisendada perioodi formaadi puhtaks tekstiks
      !!time_var := as.character(.data[[time_var]]),
      # Tee võtmeveergude tekstid UTF-8 vastavaks, et Excelisse kirjutamisel ei oleks jama
      # Enam ei ole vist vaja, kui .csv lugemisel loeme vastavalt faili kodeeringule ja 
      # oleme puhastanud tekstiveerud Excelile sobimatutest kontrollsümbolitest
      across(
        all_of(key_vars(ts_data)),
        # Paranda/asenda UTF-8 mitteühilduvad sümbolid mingi krõnksuga
        ~ stringi::stri_enc_toutf8(.x, validate = TRUE)
        # Jäta alles ainult kehtivad prinditavad tähemärgid. Mitteprinditavate asemel tühik
        # ~ stringi::stri_replace_all_regex(.x, "[^\\p{L}\\p{N}\\p{P}\\p{Z}]", " ")
      )
    ) |>
    
    # Korrasta veergude järjekord ja nimetused
    select(
      # Võtmeveerud ja periood
      all_of(key_vars(ts_data)),
      all_of(time_var),
      Mudel = .model,
      Prognoos = .mean,
      Prognoosi_sd = prognoosi_sd,
      `CV %` = cv_pct,
      `95% alumine` = `lower`,
      `95% ülemine` = `upper`,
      Tegelik = tegelik,
      Viga = viga,
      # Standardiseeritud prognoosiviga ehk z-skoor
      `z-skoor` = z_skoor,
      `Vea %` = viga_pct,
      hoiatus_1, 
      hoiatus_2,
      hoiatus_3
    ) 
  
  return(
    list(
      prognoosid = prognoosid,
      exceli_tabel = exceli_tabel
    )
    
  )

} # end find_ts_reliability


# Töötle fail ----

# Loe .csv fail
data <- loe_ja_puhasta_csv(failinimi)

# print(data)
# str(data)

# Teisenda Statistikaameti näitajate aruanne aegridadeks sobivale pikale kujule
data <- teisenda_aruanne_pikaks(data)

# print(data)
# str(data)

# Kvartaliandmete teisendamiseks tsibble formaati tuleb teisendada tekstiline kvartal (nt "2021 I kvartal") 
# spetsiaalseks ajaklassiks yearquarter ning seejärel määrata indeks ja võtmed funktsiooniga as_tsibble()

ts_data <- data |>
  
  # Teisenda tsibble objektiks
  as_tsibble(
    # Määrab ajatelje ([1Q] sagedusega).
    index = Periood,
    # Määrab tunnused, mis eristavad erinevaid aegridasid (igal näitaja ja tegevusala paaril on oma iseseisev aegrida).
    # Seeriate võtmemuutujad: jäta muutujatest välja perioodi ja väärtuse muutujad
    key = setdiff(colnames(data), c("Periood", "value"))
  )

# print(ts_data)
# str(ts_data)

# Tuvasta automaatselt aegrea sagedus: 4 kvartalite puhul, 12 kuude puhul
freq <- guess_frequency(ts_data$Periood)

# Aastane muutus
ts_diff <- ts_data |> 
  # 1. Veendume, et ajareal poleks puuduvaid kvartaleid (hoiab ära nihkevead)
  fill_gaps() |> 
  # 2. Tagame selgesõnalise grupeerimise iga unikaalse seeria lõikes
  group_by_key() |>
  # 3. Arvutame erinevuse ja soovi korral ka % kasvu
  mutate(
    diff_yoy = difference(value, lag = freq),
    pct_yoy  = round((value / lag(value, n = freq) - 1) * 100, digits = 1)
  ) |> 
  ungroup() |> 
  # Jäta ainult viimane periood
  # filter_index(as.character(max(ts_data[[index_var(ts_data)]], na.rm = TRUE)))
  # filter_index(as.character(max(ts_data$Periood, na.rm = TRUE)))
  # filter(Periood == max(Periood, na.rm = TRUE)) |> 
  
  # Et oleks mugav View-ga perioodi filtreerida
  as_tibble() |> 
  mutate(Periood = as.character(Periood))
    

# Leia aegridade usaldusväärsuse hinnangud
res <- find_ts_reliability(ts_data)

# Prognooside ja tegelike väärtuste võrdlus Excelisse sobivana
ts_rel <- res$exceli_tabel

# Prognoosid koos mudeliga
prognoosid <- res$prognoosid

# print(ts_rel)
# str(ts_rel)

# Kuva kõigi võtmemuutujate olulisemad erinevused korraga ----
prognoosid |> 
  
  # Jäta ainult huvipakkuvad prognoosid
  semi_join(
    ts_rel |>
      filter(
        # str_detect(Tegevusala, "Kokku "),
        # str_detect(Lisadimensioon, "Kokku"),
        # str_detect(Näitaja, "muutus", negate = TRUE),
        # Tegelik > 1000000,
        abs(`z-skoor`) >= 2
        # `Maksu liik` == "Maksud"
        
      ), 
    by = key_vars(ts_data)
  ) |>
  
  autoplot(ts_data, level = c(80, 95)) +
  # 2. Jagame paneelideks mitme võtme kombinatsiooni alusel
  facet_wrap(
    # vars(`Piirkond/Haldusüksus`, Lisadimensioon), 
    # vars() ootab sümboleid või loendit väljenditest, samas kui key_vars() tagastab tavalise tekstivektori (nt c("Näitaja", "Reisi eesmärk")).
    # Funktsioon rlang::syms() teisendab tekstilised veerunimed sümboliteks, mida saab operaatoriga !!! (splice) funktsiooni vars() sees lahti pakkida
    vars(!!!syms(key_vars(ts_data))),
    # Kuvab väärtused (graafiku päise tekstid) automaatselt ühel real sobiva eraldajaga (vaikimisi ,)
    labeller = labeller(.default = label_value, .multi_line = FALSE),
    scales = "free_y" 
  ) +
  labs(
    title = paste("Valitud prognoosid koos tegelike andmetega", str_split_i(failinimi, "_", 1), prognoosid$Periood[1]),
    y = "Väärtus",
    x = "Periood"
  ) +
  theme_minimal() +
  theme(legend.position = "bottom")

# Kirjuta Exceli faili
# Võta kõik sümbolid stringi algusest kuni esimese alakriipsuni (alakriipsu kaasamata)
# str_extract(failinimi, "^[^_]+")
# str_split_i(failinimi, "_", 1)
write.xlsx(ts_rel, file = paste(str_split_i(failinimi, "_", 1), "näitajate analüüs.xlsx"))


# Illustreeri graafiliselt 

# Filtreeri välja üks konkreetse näitaja ja joonista prognoosi koos ajalooga
unique(ts_data$Näitaja)
unique(ts_data$Tegevusala)
unique(ts_data$Lisadimensioon)
unique(ts_data$Kaubagrupp)
unique(prognoosid$.model)

naitaja_valik = "Tuuleelektrijaamade kasutatud võimsus, MW"
tegevusala_valik = "Info ja side"
lisadimensiooni_valik <- "Majad"
mudeli_valik <- unique(prognoosid$.model) # "auto_arima"

prognoosid |>
  filter(
    Näitaja == naitaja_valik, 
    Tegevusala == tegevusala_valik,
    .model %in% mudeli_valik
    ) |>
  autoplot(ts_data, level = c(80, 95)) +
  labs(
    title = paste0("Kvartaliandmete prognoos (", mudeli_valik, ")"),
    subtitle = paste(naitaja_valik, tegevusala_valik, sep = " ja "),
    x = "Kvartal",
    y = "Väärtus"
  ) +
  theme_minimal()


# Kuva ühe näitaja mitu tegevusala korraga
prognoosid |>
  filter(
    Näitaja == naitaja_valik, 
    .model %in% mudeli_valik
    ) |>
  # Funktsioonis autoplot() (pakett feasts / fabletools) värvitakse usaldusvahemike taustad (fill) ja 
  # prognoosijooned (colour) vaikimisi mudeli (.model) alusel.
  # Tahan kõik usaldusvahemikud sama värvi.
  mutate(.model = mudeli_valik[1]) |> 
  
  autoplot(ts_data, # |> filter(Näitaja == naitaja_valik), 
           level = c(80, 95)) +
  facet_wrap(~ Tegevusala, scales = "free_y") +
  labs(
    title = paste0("Prognoosid tegevusalade lõikes: ", naitaja_valik),
    x = "Kvartal",
    y = "Väärtus"
  ) +
  theme_minimal() +
  theme(legend.position = "none")


# Kuva ühe tegevusala mitu näitajat korraga
prognoosid |>
  filter(
    Tegevusala == tegevusala_valik, 
    .model %in% mudeli_valik
  ) |>
  # Funktsioonis autoplot() (pakett feasts / fabletools) värvitakse usaldusvahemike taustad (fill) ja 
  # prognoosijooned (colour) vaikimisi mudeli (.model) alusel.
  # Tahan kõik usaldusvahemikud sama värvi.
  mutate(.model = mudeli_valik[1]) |> 
  
  autoplot(ts_data, 
           level = c(80, 95)) +
  facet_wrap(~ Näitaja, scales = "free_y") +
  labs(
    title = paste0("Prognoosid näitajate lõikes: ", tegevusala_valik),
    x = "Kvartal",
    y = "Väärtus"
  ) +
  theme_minimal() +
  theme(legend.position = "none")


# Kuva mitu kaubagruppi korraga
prognoosid |>
  filter(
    # Tegevusala == tegevusala_valik, 
    .model %in% mudeli_valik
  ) |>
  # Funktsioonis autoplot() (pakett feasts / fabletools) värvitakse usaldusvahemike taustad (fill) ja 
  # prognoosijooned (colour) vaikimisi mudeli (.model) alusel.
  # Tahan kõik usaldusvahemikud sama värvi.
  mutate(.model = mudeli_valik[1]) |> 
  
  autoplot(ts_data, 
           level = c(80, 95)) +
  facet_wrap(~ Kaubagrupp, scales = "free_y") +
  labs(
    title = paste0("Prognoosid kaubagruppide lõikes"),
    x = "Periood",
    y = "Väärtus"
  ) +
  theme_minimal() +
  theme(legend.position = "none") 


# Kuva ühe näitaja mitu toodet korraga
prognoosid |>
  filter(
    Näitaja == naitaja_valik, 
    Toode %in% c("Jäätis, t", "Puidust uksed, ukseraamid, -piidad, lävepakud, tk", 
                 "Põlevkivikütteõli jm kütteõli väävlisisaldusega mitte rohkem kui 1 massiprotsent, tuhat t",
                 "Vaibad ja vaipkatted, m²"),
    .model %in% mudeli_valik
  ) |>
  # Funktsioonis autoplot() (pakett feasts / fabletools) värvitakse usaldusvahemike taustad (fill) ja 
  # prognoosijooned (colour) vaikimisi mudeli (.model) alusel.
  # Tahan kõik usaldusvahemikud sama värvi.
  mutate(.model = mudeli_valik[1]) |> 
  
  autoplot(ts_data, 
           level = c(80, 95)) +
  facet_wrap(~ Toode, scales = "free_y") +
  labs(
    title = paste0("Prognoosid näitajate lõikes: ", naitaja_valik),
    x = "Kvartal",
    y = "Väärtus"
  ) +
  theme_minimal() +
  theme(legend.position = "none")

# Kuva ühe näitaja mitu elektritootja liiki korraga
prognoosid |>
  filter(
    Näitaja == naitaja_valik, 
    # Toode %in% c("Jäätis, t", "Puidust uksed, ukseraamid, -piidad, lävepakud, tk", 
    #              "Põlevkivikütteõli jm kütteõli väävlisisaldusega mitte rohkem kui 1 massiprotsent, tuhat t",
    #              "Vaibad ja vaipkatted, m²"),
    .model %in% mudeli_valik
  ) |>
  # Funktsioonis autoplot() (pakett feasts / fabletools) värvitakse usaldusvahemike taustad (fill) ja 
  # prognoosijooned (colour) vaikimisi mudeli (.model) alusel.
  # Tahan kõik usaldusvahemikud sama värvi.
  mutate(.model = mudeli_valik[1]) |> 
  
  autoplot(ts_data, 
           level = c(80, 95)) +
  facet_wrap(~ `Elektritootja liik`, scales = "free_y") +
  labs(
    title = paste0("Prognoosid näitajate lõikes: ", naitaja_valik),
    x = "Kvartal",
    y = "Väärtus"
  ) +
  theme_minimal() +
  theme(legend.position = "none")


# Kuva ühe lisadimensiooni graafik
prognoosid |>
  filter(
    Lisadimensioon == lisadimensiooni_valik
  ) |>
  # Funktsioonis autoplot() (pakett feasts / fabletools) värvitakse usaldusvahemike taustad (fill) ja 
  # prognoosijooned (colour) vaikimisi mudeli (.model) alusel.
  # Tahan kõik usaldusvahemikud sama värvi.
  mutate(.model = mudeli_valik[1]) |> 
  
  autoplot(ts_data, level = c(80, 95)) +
  labs(
    title = paste0("Kvartaliandmete prognoos (", mudeli_valik, ")"),
    subtitle = paste(lisadimensiooni_valik),
    x = "Kvartal",
    y = "Väärtus"
  ) +
  theme_minimal()
  
# Kuva ühe Kaubagrupi graafik
prognoosid |>
  filter(
    Kaubagrupp == "Eluase"
  ) |>
  # Funktsioonis autoplot() (pakett feasts / fabletools) värvitakse usaldusvahemike taustad (fill) ja 
  # prognoosijooned (colour) vaikimisi mudeli (.model) alusel.
  # Tahan kõik usaldusvahemikud sama värvi.
  mutate(.model = mudeli_valik[1]) |> 
  
  autoplot(ts_data, level = c(80, 95)) +
  labs(
    title = paste0("Prognoos (", mudeli_valik, ")"),
    subtitle = "Toit ja mittealkohoolsed joogid", #paste(lisadimensiooni_valik),
    x = "Kvartal",
    y = "Väärtus"
  ) +
  theme_minimal()

# Kuva kõigi võtmemuutujate olulisemad erinevused korraga pikemalt, kasutades surrogaatvõtit

prognoosid_crop <- prognoosid |>

  # Jäta ainult huvipakkuvad prognoosid
  semi_join(
    ts_rel |>
      filter(
        Tegelik > 100,
        abs(`z-skoor`) > 2
      ) |>
      arrange(desc(abs(`z-skoor`))),
    by = key_vars(ts_data)
  ) |>

  # # Pane kõik võtmemuutujad kokku surrogaatvõtmeks
  # unite(
  #   col = "Surrogate_key",
  #   all_of(key_vars(ts_data)),
  #   sep = " ",
  #   remove = FALSE  # eemaldab vanad võtmeveerud (kui soovid jätta alles, pane FALSE)
  # ) |> 
  # 
  # # Tekkis tibble. Tee uuesti tsibble-ks uue surrogaatvõtmega
  # as_tsibble(
  #   key = c(Surrogate_key, .model),
  #   index = !!index_var(ts_data)
  # ) |> 
  
  # Pane kõik võtmemuutujad kokku surrogaatvõtmeks
  mutate(
    surrogate_key = do.call(paste, c(across(all_of(key_vars(ts_data))), sep = " "))
  )  
  
ts_data_crop <- ts_data |> 
  
  # Pane kõik võtmemuutujad kokku surrogaatvõtmeks
  mutate(
    surrogate_key = do.call(paste, c(across(all_of(key_vars(ts_data))), sep = " "))
  ) |> 
  
  # Jäta valitud prodnoosidele vastavad aegread
  semi_join(prognoosid_crop, by = "surrogate_key")

prognoosid_crop |> 
  
  # Funktsioonis autoplot() (pakett feasts / fabletools) värvitakse usaldusvahemike taustad (fill) ja 
  # prognoosijooned (colour) vaikimisi mudeli (.model) alusel.
  # Tahan kõik usaldusvahemikud sama värvi.
  # mutate(.model = .model[1]) |> 
  
  autoplot(ts_data_crop, level = c(80, 95)) +
  facet_wrap(~ surrogate_key, scales = "free_y") +
  labs(
    title = paste0("Valitud prognoosid"),
    x = "Periood",
    y = "Väärtus"
  ) +
  theme_minimal() +
  theme(legend.position = "none")


# Uuri aegridade dekompositsiooni

# Eeldame ühte konkreetset seeriat ts_data seast:
unique(ts_data$Näitaja)
unique(ts_data$`Reisi eesmärk`)

ts_single <- ts_data |> 
  filter(
    Näitaja == "Ööbimisega sisereiside arv, tuhat",
    `Reisi eesmärk` == "Tuttava või sugulase külastamine"
  )

# STL dekomponeerimine
dcmp <- ts_single |>
  model(stl = STL(value ~ trend(window = 13) + season(window = "periodic")))

# str(dcmp)

# Komponentide automaatne visualiseerimine (autoplot)
components(dcmp) |> 
  autoplot() +
  labs(
    title = "Aegrea STL dekomponeerimine",
    subtitle = "Algandmed, trend, hooajalisus ja jäägid"
  )



# Dekomponeerimisel põhinev prognoos
fit <- ts_single |>
  model(
    dcomp_arima = decomposition_model(
      STL(value ~ trend() + season()),
      ARIMA(season_adjust ~ pdq()), # prognoosib sesoonsuseta rida
      SNAIVE(season_year)           # prognoosib perioodilist komponenti
    )
  )

# str(fit)

# Prognoosi 8 kvartalit ette ja kuva graafikul
prognoosid <- fit |> 
  forecast(h = "2 years") 

prognoosid |> 
  autoplot(ts_single) +
  labs(title = "Dekomponeeritud aegrea prognoos 2 aastaks ette")


# Kõigi seeriate dekompositsioon ----

# 1. Kõigi seeriate dekomponeerimine ja komponentide vaatamine

# 1. Kontrolli, kas on puuduvaid kvartaleid (ajaindeksi lüngad)
has_gaps(ts_data)
scan_gaps(ts_data)

# 2. Kontrolli, millistes seeriates on konkreetselt NA väärtused
ts_data |> 
  as_tibble() |> 
  group_by(`Reisi eesmärk`) |> 
  summarise(
    na_count = sum(is.na(value)),
    total = n()
  ) |> 
  filter(na_count > 0)

# 2. Lahendus: Lünkade täitmine ja interpoleerimine enne mudelit
# fable ökosüsteemis on standardne lahendus täita lüngad ajaindeksis (fill_gaps()) ning 
# interpoleerida puuduvad väärtused funktsiooniga interpolate() või lineaarse lähendusega:

# 1. Täidame indeksi lüngad ja interpoleerime puuduvad väärtused
ts_clean <- ts_data |>
  fill_gaps() |>
  # Interpoleerime NA väärtused ARIMA abil seeriate kaupa
  model(arima_impute = ARIMA(value)) |>
  interpolate(ts_data)

# Kui puuduvad väärtused on tegelikult 0-d (nt mõnel kvartalil reise ei toimunud):
# ts_clean <- ts_data |>
#   fill_gaps(value = 0)

# Alternatiiv (kui soovid kiiret lineaarset/viimase väärtuse asendust ilma mudelita):
# library(tidyr)
# ts_clean <- ts_data |> fill_gaps() |> mutate(value = zoo::na.approx(value, na.rm = FALSE))

# Või tidyr::fill() abil
# Fills missing values in selected columns using the next or previous entry. 
# This is useful in the common output format where values are not repeated, and are only recorded when they change.
# ts_clean <- ts_data |> fill_gaps() |>
#   tidyr::fill(value, .direction = "down")  # STL ei luba NA-väärtusi

# Kui soovid esmalt kõigi 10 seeria komponendid (trend, sesoonsus, jääk) kätte saada ja analüüsida:

# 1. Dekomponeeri kõik seeriad korraga STL meetodiga
dcmp_all <- ts_clean |>
  model(stl = STL(value ~ trend() + season(window = "periodic")))

# 2. Eralda kõigi seeriate komponendid (tulemuseks on tsibble kõigi võtmetega)
components_all <- components(dcmp_all)

# Soovi korral filtreeri ja kuva ühe konkreetse eesmärgi komponendid:

components_all |>
  filter(`Reisi eesmärk` == "Tuttava või sugulase külastamine") |>
  autoplot()

# 3. Terve mudeliahela käivitamine puhtal andmestikul
# Nüüd jooksevad nii STL kui ka dekompositsioonipõhised mudelid ilma vigadeta:

fit_all <- ts_clean |>
  model(
    # A. Dekompositsioon + ARIMA
    dcomp_arima = decomposition_model(
      STL(value ~ trend() + season(window = "periodic")),
      ARIMA(season_adjust),
      SNAIVE(season_year)
    ),
    # B. Dekompositsioon + ETS
    dcomp_ets = decomposition_model(
      STL(value ~ trend() + season(window = "periodic")),
      ETS(season_adjust ~ season("N")),
      SNAIVE(season_year)
    )
  ) # |>
  # # C. 50/50 Ansambel
  # mutate(
  #   # ensemble = (dcomp_arima + dcomp_ets) / 2 # ei tööta siin
  #   ensemble = combination_model(dcomp_arima, dcomp_ets, weights = c(0.5, 0.5)) # ei tööta siin
  # )

# See viga tekib seetõttu, et combination_model() on loodud kasutamiseks funktsiooni model() sees mudelifunktsioonina, 
# mitte mutate() sees juba sobitatud mudelitulpade peal. 
# Samal ajal takistab decomposition_model() pesastatud ülesehitus selle otsest kombineerimist mable sees.

# Kõige puhtam, lollikindlam ja ametlik fable töövoog selliste mudelite kombineerimiseks on teha ansambel prognoositulemuste (fable) tasemel.

# Prognoosime mõlema mudeliga korraga ja liidame 50/50 ansambli otse prognoositabelisse:

# 2. Koosta prognoosid (nt 2 aastat / 8 kvartalit)
fc_all <- fit_all |>
  forecast(h = "2 years")

# 3. Arvuta ansambel (50/50 kaalutud keskmine jaotustest)
# Ei jookse kokku metaandmete vigadega: Hoiab ära build_mable() ja combination_model() sisemised konfliktid.

# Käsitleb määramatust korrektselt: (value[1] + value[2]) / 2 ei arvuta mitte ainult punktprognoosi keskmist, 
# vaid kombineerib ka prognoosi veavahemikud (prediction intervals).
fc_ensemble <- fc_all |>
  # fc_all on fable (mis baseerub tsibble struktuuril) ning tsibble reeglite kohaselt ei tohi ajaindeksit (Periood) 
  # panna funktsiooni group_by() sisse tavalise rühmitustunnusena.

  # Selleks, et saaks vabalt rühmitada korraga võtmete ja indeksi (Periood) järgi, tuleb objekt enne summarise() 
  # tehet korraks vabastada tsibble piirangutest käsuga as_tibble(), teha keskmistamine ära ning 
  # seejärel vormistada see tagasi fable objektiks funktsiooniga as_fable().
  as_tibble() |>
  group_by(Näitaja, `Reisi eesmärk`, Periood) |>
  summarise(
    # Tehe ei liida kokku pelgalt keskväärtusi, vaid arvutab matemaatilise tehte kahe jaotusega:
    # Uus jaotus = 1/2 ARIMA + 1/2 ETS
    # Mõju prognoosile:Säilitab prognoosivea ja määramatuse: Uue jaotuse keskväärtus on mõlema mudeli keskmine, 
    # kuid sellel on ka reaalne hajuvus. (Var > 0).
    # Kuvab korrektsed usaldusvahemikud: Graafikul autoplot() tekivad ansamblile realistlikud 80% ja 95% prognoosikoridorid.
    # Kuna kasutada: Kui soovid korrektset prognoosimudelit, kus lisaks keskmisele ootusele soovid hinnata ka parimat/halvimat stsenaariumi ning riske.
    value = (value[1] + value[2]) / 2,   # liidab tõenäosusjaotused, annab edasi adekvaatse hinnangu tuleviku määramatusele.
    .mean = mean(.mean),
    .groups = "drop"
  ) |>
  mutate(.model = "ensemble") |>
  as_fable(
    index = Periood, 
    key = c(Näitaja, `Reisi eesmärk`), 
    response = "value", 
    distribution = value
  )

# 4. Ühenda kõik kolm prognoosi üheks tabeliks
fc_final <- bind_rows(fc_all, fc_ensemble)

# Tulemuste visualiseerimine

fc_final |>
  filter(`Reisi eesmärk` == "Tuttava või sugulase külastamine") |>
  autoplot(ts_clean |> filter_index("2018 Q1" ~ .), level = NULL) +
  labs(
    title = "Puhkusereiside prognoos: ARIMA vs ETS vs Ansambel",
    y = "Tuhat reisi",
    x = "Kvartal"
  ) +
  theme_minimal()
