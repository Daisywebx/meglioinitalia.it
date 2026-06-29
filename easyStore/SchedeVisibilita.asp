<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setUp/cnfStore.asp"-->
<%
If TipoUtente<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If

Dim valore, campo
Dim SchedaID
Dim SQL, rs
Dim bolCreaIco, NomeFile
Dim objFS, fs
Dim NomeFileFull, NomeIcoFull

'Dim IcoDimensioneW, IcoDimensioneH
Dim ParamBack
Dim NomeFileZoom

campo = Request("campo")
valore = Request("valore")
SchedaID = Request("SchedaID")
If valore="" Then valore = Request("v")

ParamBack = ParamPagina(Request.QueryString, "SchedaID")
ParamBack = ParamPagina(ParamBack, "SchedaIDsel")
ParamBack = ParamPagina(ParamBack, "campo")
ParamBack = ParamPagina(ParamBack, "backpage")
ParamBack = ParamPagina(ParamBack, "valore")
ParamBack = replace(ParamBack,"visibilitasel=","visibilita=")
ParamBack = "SchedaID=" & SchedaID & ParamBack

backpage = StoreElencoBack & "?" & ParamBack & "#scheda"& SchedaID
If request("backpage") = "SEO" Then backpage = "/easyStore/SEOMod.asp?" & ParamBack
If request("back") = "pub" Then backpage = "/easyStore/SchedeVedi.asp?VediAdmin=1&SchedaID=" & SchedaID
'ATTENZIONE!! righe sotto superate dal replace visibilitasel
'If Request("SchedaIDsel")="" Then		'se ho selezionato una scheda sola, evito la visibilità, altrimenti trovo la pagina di ritorno vuota
'	backpage = backpage & "&visibilita=" & lcase(campo)
'End If


If BaseDatiSito = "MySql" Then
  If Valore="True" OR Valore = "1" Then Valore="'1'"
  If Valore="False" OR Valore = "0" Then Valore="'0'"
End If


If SchedaID<>"" Then
	ConnectionApri()
	SQL="UPDATE CatSchede SET Sch"& campo & "=" & Valore & ""
	SQL = SQL & ", SchDataMod=Now()"
	SQL = SQL & " WHERE SchedaID=" & SchedaID
'	Response.Write SQL
'	Response.End
	Set rs = Server.CreateObject("ADODB.Recordset")
	rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic 
	
	If bolCreaIco = True Then
	  SQL="SELECT SchFotoM FROM CatSchede WHERE SchedaID=" & SchedaID
	  rs.Open SQL, Connection
	  If rs.EOF Then
	  	NomeFile = ""
	  Else
	 	 NomeFile = rs("SchFotoM") ' Questo campo è sempre presente
	  End If
	  rs.Close
	End If
	Set rs = Nothing
		
	If NomeFile<>"" AND bolCreaIco=False Then 
		Set fs = Server.CreateObject("Scripting.FileSystemObject")
		NomeFile = Server.MapPath(eSImgPerc & campo & "/" & NomeFile)
		If fs.FileExists(NomeFile) Then 
			fs.DeleteFile NomeFile
		End If 
		Set fs = Nothing
	End If
End If
ConnectionChiudi()



Response.Redirect backpage
%> 