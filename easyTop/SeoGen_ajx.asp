<!--#include virtual="/easyAdmin/ASPheader.asp"--> 
<!--#include virtual="/easyTop/setup/cnftop.asp"-->
<% 

'*** REV. Davide 2024-07-25

Dim PresetID
Dim maxLunghezza, maxStringhe, langSel
Dim SQL, rs, SelectSQL
Dim stringa, strIncipit
Dim arrRecord,totRecord
Dim oJSON, jsonstring
Dim i

strIncipit = ""

maxLunghezza = FixNumInt(Request("length"),100)
maxStringhe = FixNumInt(Request("qty"),3)
presetID = FixNumInt(Request("PresetID"),1)
langSel = FixNumInt(Request("lang"),0)
'jsonstring = request.form
'Response.Cookies("PresetID") = presetID

Set rs = Server.CreateObject("ADODB.Recordset")
ConnectionApri()

'*** Incipit
If maxLunghezza >100 Then
  SelectSQL = " WHERE PresetID=" & PresetID 
  If cnfSEOPresetLang=True AND langSel>0 Then SelectSQL = SelectSQL & " AND (IncipitLang=" & langSel &" OR IncipitLang=0)"
  
  SQL = "SELECT IncipitTesto FROM `seo_incipit` " & SelectSQL & " ORDER BY RAND() LIMIT 1" 
  rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
  If not rs.EOF Then
	  strIncipit = rs("IncipitTesto") & " | "
	  maxStringhe = maxStringhe - 1
  End If
  rs.close
  
  '*** Default
  If strIncipit = "" Then
  SelectSQL = " WHERE PresetID=0"  
  If cnfSEOPresetLang=True AND langSel>0 Then SelectSQL = SelectSQL & " AND (IncipitLang=" & langSel &" OR IncipitLang=0)"
	SQL = "SELECT IncipitTesto FROM `seo_incipit` " & SelectSQL & " ORDER BY RAND() LIMIT 1" 
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
	If not rs.EOF Then
		strIncipit = rs("IncipitTesto") & " | "
		maxStringhe = maxStringhe - 1
	End If
	rs.close
  End If
End If

'*** Criteri SEO
'ATTENZIONE! Questa struttura ottimizza l'efficienza server (RANDOM calcolato su indice)
SelectSQL = " WHERE PresetID=" & PresetID 
If cnfSEOPresetLang=True AND langSel>0 Then SelectSQL = SelectSQL & " AND CriterioLang=" & langSel
'`AnagraficaID`
'SQL = "SELECT `CriterioNome`, `CriterioPeso` FROM `seo_criteri` " & SelectSQL & " ORDER BY RAND() LIMIT " & maxStringhe

SQL = "SELECT `CriterioNome`, `CriterioPeso` FROM seo_criteri AS t1 JOIN (SELECT CriterioID FROM seo_criteri "& SelectSQL&" ORDER BY RAND() LIMIT "& maxStringhe &") as t2 ON t1.CriterioID=t2.`CriterioID`" & SelectSQL
'Response.Write(SQL)
'Response.End
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
If not rs.EOF Then
	arrRecord = rs.GetRows()
	totRecord = ubound(arrRecord, 2)
Else
	totRecord = -1
End If	
rs.close
Set rs = Nothing
ConnectionChiudi()

If totRecord>0 Then
  For i=0 To totRecord
	  If i>0 Then
		  stringa = stringa & " | "& Capitalize(arrRecord(0,i))
	  Else
		  stringa = stringa  & Capitalize(arrRecord(0,i))
	  End If
  Next
  Response.Write(strIncipit & stringa)
End If
'If Instr(jsonstring,"json")>0 Then 
	
' If INSTR(jsonstring,"&_=")>0 Then
'   posiz = INSTR(jsonstring,"&_=")-1
'   'Response.Write(posiz & "<br>")
'   jsonstring = left(jsonstring,posiz)
'   'Response.Write(jsonstring)
'   'Response.End
'  End If

'  Set oJSON = New aspJSON
'  oJSON.loadJSON(jsonstring)
'  SchedaID = FixNumInt(oJSON.data("SchedaID"),0)		
'  ProdottoID = FixNumInt(oJSON.data("ProdottoID"),0)	
'  Set oJSON = Nothing
''Else
'	SchedaID = FixNumInt(Request("SchedaID"),0)
'	ProdottoID = FixNumInt(Request("ProdottoID"),0)
'End If
 %>
