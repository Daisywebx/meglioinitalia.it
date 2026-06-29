<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<%
If TipoUtente<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If  

Dim BannerID, TblRifID, SchedaID, EventiID
Dim valore, campo
Dim SQL, rs
Dim bolCreaIco, NomeFile
Dim objFS, fs
Dim NomeFileFull, NomeIcoFull

Dim ParamBack
Dim FotoGruppoSel, FotoList
Dim FotoExtraID

campo = Request("campo")
valore = Request("valore")
PageID = FixNumInt(Request("PageID"),0)
SchedaID = FixNumInt(Request("SchedaID"),0)
EventiID = FixNumInt(Request("EventiID"),0)
ModuloID = FixNumInt(Request("ModuloID"),1)
FotoList = Request("FotoList")
BannerID = FixNumInt(Request("BannerID"),0)
FotoExtraID = FixNumInt(Request("FotoID"),0)
FotoGruppoSel = FixNumInt(Request("FotoGruppoSel"),1)
ParamBack = Request.QueryString


SELECT CASE ModuloID
	Case 1
	TblRifID = "PageID"
	Case 2
	TblRifID = "SchedaID"
	Case 6
	TblRifID = "EventiID"
END SELECT


ParamBack = ParamPagina(ParamBack, "campo")
ParamBack = ParamPagina(ParamBack, "valore")
ParamBack = ParamPagina(ParamBack, TblRifID)
ParamBack = ParamPagina(ParamBack, "FotoExtraID")
ParamBack = ParamPagina(ParamBack, "FotoGruppoSel")

If BannerID>0 Then 
	If tipoUtente=999 Then
		backpage = "/easyAdmin/animazioni/BannerMod.asp?FotoExtraID=" & FotoExtraID & ParamBack 
	Else
		backPage = "/easyPages/foto/CoverMod.asp?pageid=" & pagNewsHome
	End If
Else
	If FotoGruppoSel = 9 Then
		backpage = "/easyPages/AccordionMod.asp?" & TblRifID & "=" & eval(TblRifID) & ParamBack 
	Else
		backpage = "/easyPages/Foto/FotoMod.asp?pageid="& PageID &"&FotoGruppoSel="& FotoGruppoSel & ParamBack 
	End If
End If

If BaseDatiSito = "MySql" Then
  If Valore="True" Then Valore="'1'"
  If Valore="False" Then Valore="'0'"
End If

ConnectionApri()
If FotoExtraID>0 Then
	SQL = " UPDATE FotoExtra SET Foto"& campo & "=" & Valore & ""
	SQL = SQL & " WHERE FotoExtraID=" & FotoExtraID
	Set rs = Server.CreateObject("ADODB.Recordset")
	rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic 
	Set rs = Nothing
End If
ConnectionChiudi()

Response.Redirect backpage
%> 


