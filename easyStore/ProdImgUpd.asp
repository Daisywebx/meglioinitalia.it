<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<% 
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If 

Dim SchedaID, ProdottoID, FotoExtraID
Dim ParamBack
Dim SQL, rs

errore = 0

SchedaID = Request("SchedaID")
ProdottoID = Request("ProdottoID")
FotoExtraID = Request("FotoExtraID")
ParamBack = Request("ParamBack")


backpage = "ProdMod.asp?SchedaID=" & SchedaID & "&ProdottoID="& ProdottoID & ParamBack

If FotoExtraID="" OR IsNull(FotoExtraID) Then FotoExtraID="0"


SQL = "UPDATE CatProdotti SET FotoExtraID="& FotoExtraID &" WHERE ProdottoID=" & ProdottoID
'Response.Write SQL& "<br />"
'Response.End
ConnectionApri()
Connection.Execute SQL
ConnectionChiudi()

If errore = 0 Then
	Response.Redirect backpage & "#pid" & ProdottoID
End If
%>