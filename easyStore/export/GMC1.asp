<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<% 
If TipoUtente<Redazione Then 
	If TipoUtente=0 Then
		Response.Redirect "/entra"
	Else
		Response.Redirect Userpage
	End If
End If
'https://support.google.com/merchants/answer/7439882?visit_id=637406881119841658-3206728469&hl=en&ref_topic=3164294&rd=1
'https://support.google.com/merchants/answer/160588

Const separatore = "	"		'tab non modificare
'on error resume next

Dim strCampi, strNomeCampi
Dim arrCampi, i_campi
Dim arrRecord, totRecord
Dim stringa
Dim FileDownload
Dim FileTxtFolder, FileTxtNome, FileTxtTesto
Dim SQL, rs, selectSQL, joinSQL
Dim startcrunch, crunch
Dim objFs, tf
Dim i_record

crunch = 6000
startcrunch = request("startcrunch")
If startcrunch = "" Then startcrunch = 0
FileTxtNome = "GMC.tsv"

strCampi = "DISTINCT(Catprodotti.ProdottoID), Catprodotti.ProdNome_it, CatSchede.SchDescr_it, concat('https://www." & cdsn & "/easyStore/SchedeVedi.asp?SchedaID=', CatSchede.SchedaID) as descrizione,concat('https:\\www."& cdsn &"/easyUp/store/',FotoExtra.Foto) as foto, 'in stock', Catprodotti.ProdPrezzo,Varianti.VarNome_it,Catprodotti.ProdCodEAN "
strNomeCampi = "id,title,description,link,image_link,availability,price,brand,gtin "


'*** joinSQL
If CnfStoreCategorieMulti = True Then	
	CnfCategorieTbl = "CatSchedexCategoria"
Else
	CnfCategorieTbl = "CatSchede"	
End If
joinSQL = "(CatSchede LEFT JOIN FotoExtra ON CatSchede.SchedaID=FotoExtra.SchedaID) LEFT JOIN CatProdotti ON CatSchede.SchedaID = CatProdotti.SchedaID"
If opzVarianti=True Then
	joinSQL = " Varianti RIGHT JOIN (" & joinSQL & ") ON Varianti.VariantiID = CatSchede.VariantiID"
End If
If CnfStoreCategorieMulti = True  Then
	joinSQL = "(" & joinSQL & ") LEFT JOIN CatSchedexCategoria ON CatSchede.SchedaID = CatSchedexCategoria.SchedaID"
End If
joinSQL = "(" & joinSQL & ") LEFT JOIN SottoCategoria ON " & CnfCategorieTbl & ".SubcatID = SottoCategoria.SubcatID"
joinSQL = "(" & joinSQL & ") LEFT JOIN Categoria ON " & CnfCategorieTbl & ".CategoriaID = Categoria.CategoriaID"
joinSQL = "Settore RIGHT JOIN (" & joinSQL & ") ON Categoria.SettoreID = Settore.SettoreID"
joinSQL = " FROM " & joinSQL

'*** selectSQL
selectSQL = " WHERE CatSchede.SchVisibile='1' AND SettoreVisibilita=1 AND CatVisibilita=1 AND CatProdotti.ProdVisibile='1'"

'*** LETTURA DB
SQL = "SELECT " & strCampi & joinSQL
SQL = SQL & selectSQL & " GROUP BY Catprodotti.ProdottoID"
SQL = SQL & " ORDER BY CatSchede.SchedaID, CatProdotti.ProdottoID, FotoList"
'SQL = SQL & " LIMIT " & startCrunch & "," & Crunch
'Response.Write(SQL)
'Response.End

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
If not rs.EOF Then
	arrRecord = rs.GetRows()
	totRecord = cdbl(UBOUND(arrRecord,2))
Else
	totRecord = -1
End If
rs.Close
ConnectionChiudi()

If totRecord>-1 Then
	arrCampi = split(strNomeCampi,",")
	'FileTxtTesto = replace(strNomeCampi,",", separatore)& vbcrlf
	Response.Write(replace(strNomeCampi,",", separatore)& vbcrlf)
	For i_record=0 To totRecord
		For i_campi=0 to Ubound(arrCampi)
			'FileTxtTesto = FileTxtTesto &  Trim(arrRecord(i_campi, i_record)) & separatore
			Response.Write("""" & Trim(arrRecord(i_campi, i_record)) & """"& separatore)
		Next
		'FileTxtTesto = FileTxtTesto & vbcrlf
		Response.Write(vbcrlf)
	Next

''	'*** Creo file 
'	FileTxtFolder = "/easyUp/MailingList/"
'	FileTxtNome = "MailingList_"& TipoAnagrafica &".csv"
'	FileDownload = FileTxtFolder & FileTxtNome
'	ScriviTesto FileTxtFolder, FileTxtNome, FileTxtTesto, 0	
'
'	'Response.Write(FileTxtNome & "***********************<br />")
'	'Response.End
'	Set objFs = Server.CreateObject("Scripting.FileSystemObject")
'	Set tf = objFs.CreateTextFile(Server.MapPath(FileTxtNome))
'	tf.Writeline(strIntestazione)
'	For i=0 to totRecord
'		For i_campi=0 To UBOUND(arrCampi) 
'			tf.Write(arrRecord(0,i_campi))
'			If  i_campi=UBOUND(arrCampi) Then
'				tf.Write(vbcrlf)
'			Else
'				tf.Write("|")
'			End IF
'		Next
'	Next
'	
'	
	Response.ContentType = "text/csv"	
	''Response.write FileTxtTesto
	Response.AddHeader "Content-Disposition", "filename="& FileTxtNome &";"
Else
	Response.Write("Nessun risultato trovato")
End If 
 %>
