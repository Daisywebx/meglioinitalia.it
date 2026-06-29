<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setUp/cnfStore.asp"-->
<%
If TipoUtente<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If

ModuloID = 2

Dim valore, campo
Dim SQL, rs
Dim bolCreaIco, NomeFile
Dim objFS, fs
Dim NomeFileFull, NomeIcoFull
Dim FotoGruppo
Dim SchedaID
Dim ParamBack
Dim FotoID

campo = Request("campo")
valore = Request("valore")
SchedaID = FixNumInt(Request("SchedaID"),0)
FotoID = FixNumInt(Request("FotoID"),0)


ParamBack = ParamPagina(Request.QueryString, "campo")
ParamBack = ParamPagina(ParamBack, "valore")

If left(ParamBack,1)="&" Then ParamBack = right(ParamBack,len(ParamBack)-1)
If Request("FotoGruppo") = "9" Then
	backpage = "/easyPages/AccordionMod.asp?" & ParamBack 
Else
	backpage = "/easyStore/foto/FotoMod.asp?" & ParamBack  
End If

If BaseDatiSito = "MySql" Then
  If Valore="True" Then Valore="'1'"
  If Valore="False" Then Valore="'0'"
End If

ConnectionApri()
If SchedaID>0 Then
	SQL="UPDATE FotoExtra SET Foto"& campo & "=" & Valore & ""
	SQL = SQL & " WHERE FotoExtraID=" & FotoID
'	Response.Write SQL
'	response.End
	Connection.Execute SQL
	
	If cnfStoreSwapIco=True Then
		SQL = "UPDATE `catschede` left join fotoextra on catschede.SchedaID=fotoextra.SchedaID set SchFotoSwap=Foto WHERE FotoGruppo=1 AND FotoList=2 AND FotoVisibile='1'"
		Connection.Execute SQL
	End If
	
End If

ConnectionChiudi()
Response.Redirect backpage
%> 


