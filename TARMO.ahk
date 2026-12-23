;T.A.R.M.O: Todella Ammattimainen, Reipas ja Mukautuva Ohjelma © 2026 by Toni Tonteri is licensed under CC BY-NC-SA 4.0. To view a copy of this license, visit https://creativecommons.org/licenses/by-nc-sa/4.0/
;2.0.2
versio := "2.0.2"


#Requires AutoHotkey v2.0
#SingleInstance Force

FileEncoding("UTF-8")

; ===== VIDEO SPLASH SCREEN =====

videoPath := A_ScriptDir "\tarmonTarpeelliset\tarmologo.mp4"

; Create a borderless window
splash := Gui("-Caption +AlwaysOnTop")
splash.BackColor := "Black"

; Add Windows Media Player control
player := splash.Add("ActiveX", "w400 h300", "WMPlayer.OCX")

; Configure playback
player.Value.settings.autoStart := false
player.Value.settings.volume := 0
player.Value.uiMode := "none"
player.Value.URL := videoPath

; Show splash screen centered
splash.Show("w400 h300 Center")

; Start video
player.Value.controls.play()

; Wait until video finishes
Sleep(300)

while (player.Value.playState != 1) {
    Sleep(100)
}

; Close splash screen
splash.Destroy()

TraySetIcon A_ScriptDir "\tarmonTarpeelliset\tarmologo.ico"

;Tehdään hätästop painamalla Esc-näppäintä
Esc::
{
	MsgBox "Painoit 'HÄTÄSEIS'-nappia, prosessi on nyt keskeytetty."
	ExitApp
}

;VaraTarmon alustus
try ;Katsotaan löytyykö VaraTarmo jo
{
	varaTarmo := FileOpen(A_ScriptDir "\VaraTarmo.ahk", "r")
	varaTarmo.Close()
}
catch OSError ;Tämä ottaa kiinni jos filua ei löydy
{
	MsgBox "VaraTarmoa ei ole vielä asennettu, paina OK asentaaksesi sen."
	Download "https://raw.githubusercontent.com/avaruusvelho/Nidetunnus-apuri/refs/heads/main/VaraTarmo.ahk", "VaraTarmo.ahk"
}

uudelleenAloitus:

; Tehdään seuraavaksi alkuvalikko
MyGui := Gui()
MyGui.Title := "T.A.R.M.O"
MyGui.Add("Text", "w200 Center", "T.A.R.M.O:")
MyGui.Add("Picture", "w200 h-1 Center", A_ScriptDir "\tarmonTarpeelliset\tarmologo.png")
MyGui.Add("Text", "w200 Center", "Todella Ammattimainen, Reipas ja Mukautuva Ohjelma")
MyGui.Add("Text",, "Syötä tarroitettavan nimekkeen ISBN tähän:")
isbnCtrl := MyGui.Add("Edit", "w200 vISBN")
MyGui.Add("Text",, "Syötä ensimmäinen nidetunnus tähän:")
nidetunnusCtrl := MyGui.Add("Edit", "w200 vNidetunnus Uppercase")
MyGui.Add("Text",, "Syötä tarrojen kokonaismäärä tähän:")
tarramaaraCtrl := MyGui.Add("Edit", "w200 vTarramaara")
MyGui.Add("Text",, "HÄTÄSEIS-NAPPI: ESC`n")
MyGui.Add("Text",, "Valitse jompikumpi tilanteen mukaan:")
MyGui.Add("Radio", "Checked veiTulostettu", "Tarroja EI OLE tulostettu").OnEvent("Click", vaihdaStatusPaalle)
MyGui.Add("Radio", "vonTulostettu", "Tarrat ON tulostettu`n").OnEvent("Click", vaihdaStatusPois)
MyGui.Add("Text",, "Valitse genre tarvittaessa:")
listaGenreista := MyGui.Add("DropDownList", "Choose1 vValittuGenre", ["Ei genreä", "Eläimet", "Erotiikka", "Erä", "Fantasia", "Helppolukuiset", "Historia", "Huumori", "Isotekstiset", "Joulu", "Jännitys", "Katselukirjat", "Kauhu", "Novellit", "Romantiikka", "Scifi", "Selkokirjat", "Sota", "Tavutetut", "Urheilu", "Uskonto"])
MyGui.Add("Text",, "`nPaina 'OK' sulkeaksesi tämän ruudun ja`nsiirtyäksesi eteenpäin")
MyGui.Add("Button", "w100 h25", "OK").OnEvent("Click", seuraavatTarrat)
MyGui.Add("Button", "X+50", "Päivitys").OnEvent("Click", update)
MyGui.OnEvent("Close", MyGui_Close)
MyGui_Close(thisGui) {  ; Declaring this parameter is optional.
    ExitApp
}
MyGui.Show()
;Return

;Tehdään Enterille oma hotkey, joka toimii vain ensimmäisen kahden lootan kanssa
Enter::
{
	if (isbnCtrl.Focused = 1)
	{
		Sleep 50
		nidetunnusCtrl.Focus()
	}
	else if (nidetunnusCtrl.Focused = 1)
	{
		Sleep 50
		tarramaaraCtrl.Focus()
	}
	else
	{
		Send "{Enter}"
	}
}

vaihdaStatusPois(*)
{
	listaGenreista.Choose(1)
	listaGenreista.Enabled := false
}

vaihdaStatusPaalle(*)
{
	listaGenreista.Enabled := true
}

update(*)
{
	Download "https://raw.githubusercontent.com/avaruusvelho/Nidetunnus-apuri/refs/heads/main/TARMO.ahk", "temp.txt"
	try ;Koitetaan lukea ladattua tiedostoa
	{
		TempFileObj := FileOpen(A_ScriptDir "\temp.txt", "r")
		Sleep 100
		TempFileObj.ReadLine()
		uusiVersio := TempFileObj.ReadLine()
		uusiVersio := SubStr(uusiVersio, 2)
		TempFileObj.Close()
		Sleep 100
		FileDelete(A_ScriptDir "\temp.txt")
		
		if VerCompare(versio, uusiVersio) < 0
		{
			MsgBox "Päivitys löytyi, paina 'OK' aloittaaksesi päivityksen`nNykyinen versio: " versio "`nUusi versio: " uusiVersio
			Download "https://raw.githubusercontent.com/avaruusvelho/Nidetunnus-apuri/refs/heads/main/TARMO.ahk", "TARMO.ahk"
			MsgBox "Päivityksen lataus onnistui, mutta sovellus vaatii uudelleenkäynnistyksen. Paina 'OK' käynnistääksesi ohjelman uudelleen."
			Reload
			Sleep 5000
			MsgBox "Törmättiin odottamattomaan ongelmaan, käynnistä ohjelma uudestaan."
			ExitApp
		}
		else if VerCompare(versio, uusiVersio) = 0
		{
			MsgBox "Sinulla on jo uusin versio käytössä!`nNykyinen versio: " versio "`nUusi versio: " uusiVersio
		}
		else
		{
			MsgBox "Sinulla on uudempi versio kuin verkossa, tämän ei pitäisi olla mahdollista. Kysy Toni paikalle jos voit.`nNykyinen versio: " versio "`nUusi versio: " uusiVersio
		}
	}
	catch OSError ;Tämä ottaa kiinni jos syystä tai toisesta filua ei löydy
	{
		MsgBox "Jotain meni vikaan, kysy Tonilta"
		ExitApp
	}
}

seuraavatTarrat(*)
{   
	Saved := MyGui.Submit()
	
	if (Saved.Nidetunnus = "" or InStr(Saved.Nidetunnus, "179N" , 0, 1) = 0 or IsDigit(SubStr(Saved.Nidetunnus, 5)) = false)
	{
		MsgBox "Nidetunnuksessa virhe! Koitetaan uudestaan, paina 'OK' jatkaaksesi.", "Virheilmoitus"
		Reload
	}
	else if (Saved.Tarramaara = "" or IsDigit(Saved.Tarramaara) = false)
	{
		MsgBox "Tarramäärässä virhe! Koitetaan uudestaan, paina 'OK' jatkaaksesi.", "Virheilmoitus"
		Reload
	}
	else if (Saved.ISBN = "" or IsDigit(Saved.ISBN) = false)
	{
		MsgBox "ISBN:ssä oli jotain häikkää! Koitetaan uudestaan, paina 'OK' jatkaaksesi.", "Virheilmoitus"
		Reload
	}
	
	edellinenNidetunnus := Saved.Nidetunnus
	varaNidetunnus := edellinenNidetunnus ;Tämä erroreita varten
	
	;Seuraavaksi apufilun luku/teko ja säästetyn kokonaistyöajan alustus
	try ;Koitetaan lukea apufilua
	{
		HelpFileObj := FileOpen(A_Desktop "\apufilu.txt", "r")
		kokonaisAika := HelpFileObj.ReadLine()
		niteet := HelpFileObj.ReadLine()
		HelpFileObj.Close()
	}
	catch OSError ;Tämä ottaa kiinni jos syystä tai toisesta filua ei löydy
	{
		HelpFileObj := FileOpen(A_Desktop "\apufilu.txt", "rw") ;Tämä tekee uuden filun
		kokonaisAika := 0
		niteet := 0
		HelpFileObj.Close()
	}

	FileObj := FileOpen(A_Desktop "\Virhelogi.txt", "a")
	FileObj.WriteLine("---------------------------------------------UUSI SUORITUS-----------------------------------------------------")
	FileObj.WriteLine("Aloitus: " FormatTime(A_Now, ))
	aikaAlussa := A_Now
	
	tarmoLista := FileOpen(A_Desktop "\tarmolista.txt", "rw") ;Tämä tekee uuden filun power automatea varten, jossa järjestys seuraava:
	; 0: ISBN/is
	; 1: tulostettu | ei tulostettu
	; 2: genre
	; 3: nidetunnus 1
	; 4: nidetunnus 2
	; ...
	; n: nidetunnus x
	
	tarmoLista.WriteLine(Saved.ISBN "/is")
	
	; Tarkistetaan, onko tarroja tulostettu ja mennään sen mukaan
	if (Saved.onTulostettu = 1)
	{
		tarmoLista.WriteLine("tulostettu")
		tarmoLista.WriteLine("Ei genreä")
	}
	else if (Saved.eiTulostettu = 1)
	{
		tarmoLista.WriteLine("ei tulostettu")
		tarmoLista.WriteLine(Saved.ValittuGenre)
	}

	; Sitten lasketaan kaikki nidetunnukset ja kirjoitetaan ne tarmolistaan
	Loop Saved.Tarramaara
	{
		
		nidetunnuksenTallennus:
		
		; Tallennetaan seuraavaksi 8 viimeistä numeroa omiin muuttujiin
		vika := Integer(SubStr(edellinenNidetunnus, -1, 1))
		viimeisetSeitseman := Integer(SubStr(edellinenNidetunnus, -8, 7))
		tokavika := Integer(SubStr(edellinenNidetunnus, -2, 1))
		kolmasvika := Integer(SubStr(edellinenNidetunnus, -3, 1))
		neljasvika := Integer(SubStr(edellinenNidetunnus, -4, 1))
		viidesvika := Integer(SubStr(edellinenNidetunnus, -5, 1))
		kuudesvika := Integer(SubStr(edellinenNidetunnus, -6, 1))
		seitsemasvika := Integer(SubStr(edellinenNidetunnus, -7, 1))
		kahdeksasvika := Integer(SubStr(edellinenNidetunnus, -8, 1))
		loppuosa := String(viimeisetSeitseman vika)
		
		tarmoLista.WriteLine(edellinenNidetunnus)

		niteet := niteet + 1
		
		;Lasketaan seuraava nidetunnus
		viimeisetSeitseman++
		tokavika := Integer(SubStr(viimeisetSeitseman, 7, 1))
		kolmasvika := Integer(SubStr(viimeisetSeitseman, 6, 1))
		neljasvika := Integer(SubStr(viimeisetSeitseman, 5, 1))
		viidesvika := Integer(SubStr(viimeisetSeitseman, 4, 1))
		kuudesvika := Integer(SubStr(viimeisetSeitseman, 3, 1))
		seitsemasvika := Integer(SubStr(viimeisetSeitseman, 2, 1))
		kahdeksasvika := Integer(SubStr(viimeisetSeitseman, 1, 1))
		vika := Mod(((kahdeksasvika*2)+(seitsemasvika*1)+(kuudesvika*2)+(viidesvika*1)+(neljasvika*2)+(kolmasvika*1)+(tokavika*2)), 10)
		uusiloppuosa := String(viimeisetSeitseman vika)
		seuraavaNidetunnus := StrReplace(edellinenNidetunnus, loppuosa, uusiloppuosa)
		varaNidetunnus := edellinenNidetunnus
		edellinenNidetunnus := seuraavaNidetunnus
	}
	
	tarmoLista.Close()
	
	Sleep 500
	
	Run A_Desktop "\TARMOPOWER.url"
	
	; Pistetään tähän loputon looppi tarkastamaan, milloin tarmolista poistetaan eli power automate on valmis
	stillRunning := true
	While (stillRunning = true)
	{
		try ;Koitetaan lukea tarmolistaa
		{
			onkoPoistettu := FileOpen(A_Desktop "\tarmolista.txt", "r")
			onkoPoistettu.Close()
		}
		catch OSError ;Tämä ottaa kiinni kun filu on poistettu
		{
			stillRunning := false
			Break
		}
		
		Sleep 2000 ; Laitetaan tarkistamaan vain parin sekunnin välein, ettei juokse turhan nopeaa
		
		; Hätälopetus jos suorituksessa kestää yli 10 min
		If (DateDiff(A_Now, aikaAlussa, "seconds") >= 600)
		{
			MsgBox "Suorituksessa on kestänyt yli 10 minuuttia, jotain on pielessä. Sammuta Power Automate ettei jää rullaamaan taustalle. Kysy Tonia apuun jos paikkeilla"
			FileObj.WriteLine("Suoritus päättyi virheeseen. Viimeisin leikepöydälle jäänyt sisältö: " A_Clipboard " Viimeisin syötetty nidetunnus: " varaNidetunnus)
			aikaLopussa := A_Now
			FileObj.WriteLine("Lopetus: " FormatTime(A_Now, ))
			aikaKulunutSekuntit := DateDiff(aikaLopussa, aikaAlussa, "seconds")
			aikaKulunutMinuutit := aikaKulunutSekuntit / 60			
			kokonaisAika := kokonaisaika + aikaKulunutSekuntit
		
			;Kirjoitetaan apufilun päälle uusi kokonaisaika
			HelpFileObj := FileOpen(A_Desktop "\apufilu.txt", "w")
			HelpFileObj.WriteLine(kokonaisAika)
			HelpFileObj.WriteLine(niteet)
			HelpFileObj.Close()
			
			FileObj.WriteLine("Tämän suorituksen säästämä aika sekunteissa: " aikaKulunutSekuntit)
			FileObj.WriteLine("Tämän suorituksen säästämä aika minuuteissa: " Round(aikaKulunutMinuutit))
			FileObj.WriteLine("Kertynyt säästetty kokonaistyöaika sekunteissa: " kokonaisAika)
			FileObj.WriteLine("Kertynyt säästetty kokonaistyöaika minuuteissa: " Round(kokonaisAika / 60))
			FileObj.WriteLine("Nidetarrojen määrä kokonaisuudessaan tähän asti: " niteet)
			Sleep 100
			FileObj.Close()
			Sleep 100
			ExitApp
		}
		
	}
		
	aikaLopussa := A_Now
	FileObj.WriteLine("Lopetus: " FormatTime(A_Now, ))
	aikaKulunutSekuntit := DateDiff(aikaLopussa, aikaAlussa, "seconds")
	aikaKulunutMinuutit := aikaKulunutSekuntit / 60			
	kokonaisAika := kokonaisaika + aikaKulunutSekuntit
	
	;Kirjoitetaan apufilun päälle uusi kokonaisaika
	HelpFileObj := FileOpen(A_Desktop "\apufilu.txt", "w")
	HelpFileObj.WriteLine(kokonaisAika)
	HelpFileObj.WriteLine(niteet)
	HelpFileObj.Close()
	
	FileObj.WriteLine("Tämän suorituksen säästämä aika sekunteissa: " aikaKulunutSekuntit)
	FileObj.WriteLine("Tämän suorituksen säästämä aika minuuteissa: " Round(aikaKulunutMinuutit))
	FileObj.WriteLine("Kertynyt säästetty kokonaistyöaika sekunteissa: " kokonaisAika)
	FileObj.WriteLine("Kertynyt säästetty kokonaistyöaika minuuteissa: " Round(kokonaisAika / 60))
	FileObj.WriteLine("Nidetarrojen määrä kokonaisuudessaan tähän asti: " niteet)
	Sleep 500
	FileObj.Close()
	kylVaiEi := MsgBox("Valmista! Voit halutessasi aloittaa seuraavan nimekkeen tarroituksen suoraan painamalla 'Kyllä'.`nVoit myös lopettaa painamalla 'Ei'. Tässä perään myös kivaa statistiikkaa:`n------------------------------------------------------------`nTähän suoritukseen mennyt aika sekunteissa: " aikaKulunutSekuntit "`nTähän suoritukseen mennyt aika minuuteissa (pyöristettynä): " Round(aikaKulunutMinuutit) "`nKertynyt säästetty kokonaistyöaika minuuteissa (pyöristettynä): " Round(kokonaisAika / 60) "`nNidetarrojen määrä kokonaisuudessaan tähän asti: " niteet,, "YesNo")
	if kylVaiEi = "Yes"
		Reload
	else
		ExitApp
}
	
