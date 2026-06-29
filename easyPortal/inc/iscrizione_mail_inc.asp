<% 
'Dim fromWho, toWho, toBcc, Subject, Body 
'Dim ConfermaTesto
Dim PortaleID, POAzienda, POTipo
Set rs = Server.CreateObject("ADODB.Recordset")
'***Trova PortaleID
SQL = "SELECT PortaleID, PoAzienda, POTipo, login, password FROM Portale LEFT JOIN Anagrafica On Portale.AnagraficaID=Anagrafica.AnagraficaID"
If PortaleID = 0 Then
	SQL = SQL & " WHERE Portale.AnagraficaID=" & IDUtente 
Else
	SQL = SQL & " WHERE PortaleID=" & PortaleID 
End If
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
If not rs.EOF Then
	PortaleID = rs("PortaleID")
	PoAzienda = rs("PoAzienda")
	POTipo = rs("POTipo")
	login = rs("login")
	password = rs("password")
End If
rs.close


'*** INVIA MAIL ALL'ADMIN
fromWho = """"& PoAzienda &"""<" & email & ">" 'scrive il nome del mittente oltre all'indirizzo
toWho = AdminMail
toBcc = "check2@aldersoft.com"
If lcase(email)="test@aldersoft.com" Then 
	toWho = "test@aldersoft.com" 
	toBcc = ""
End If
Subject = CDSN & " - " & TitoloPagina
Body = "<p><strong>" & CDSN & "</strong><br><br>" & TitoloPagina & ":" 
Body = Body & "<br>"& LData &": <strong>" & Now() & "</strong>"
Body = Body & "<br>"& PoAzienda
Body = Body & "<br>"& LEmail &": " & email 
'Body = Body & "<br>"& LCitta&": " & citta 
Body = Body & "<br>si è iscritto"
InviaMail fromWho, toWho, toBcc, Subject, Body 

'*** INVIA MAIL ALL'Iscritto
toWho = email
toBcc = ""
Subject = CDSN & " - " & EtiBenvenuto
ConfermaTesto = "<p>Grazie per esserti registrato al primo portale italiano per ambulanti !<br></p>" &_	
"<p><em>Dal 2016 al 2019 Abbiamo testato i servizi di mercatorionale su un vetrina che esercita nei mercati di Genova traendone dati di <strong>aumento della nuova clientela</strong> e fidelizzazione esponenziale.<br><br>I prodotti visti nella vetrina online sono stati metabolizzati ancor prima di recarsi al punto vendita, creando un <strong>acquisto diretto e immediato</strong> e non più casuale e di passaggio.</em><br><br></p>"&_	
"<p>I TUOI DATI:<br>è stato creato il nuovo "& etiPortaleAzienda&": <strong>" & PoAzienda & "</strong>"&_	
"<br>" & LLogin & ": " & login &_	
"<br>" & LPsw & ": " & password &_	
"<br><br>Invita il maggior numero di colleghi a partecipare !<br><br>Più siamo e maggiore sarà la clientela che vedrà e acquisterà i tuoi prodotti !<br><br></p>" &_
"<p>Benvenuto su <strong>" & CDSN & " </strong>!</p>" &_
"<p>Creato da un <strong>ambulante</strong>, per gli <strong>ambulanti</strong>.</p>" &_
"<p><a href=""https://www.mercatorionale.com/easyPortal/CatalogoMod.asp"">Inizia subito <strong>caricando il primo prodotto !</strong></a>"
	 
Body = ConfermaTesto
InviaMail fromWho, toWho, toBcc, Subject, Body 
'*** // Invia Mail 
%>