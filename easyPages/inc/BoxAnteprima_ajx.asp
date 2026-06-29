<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncUpload.asp"-->
<!--#include virtual="/easyAdmin/class/aspJSON.asp"-->
<% 
Dim MenuParent, MenuParent2
Dim StileSub
Dim BoxStart, BoxStop
Dim oJSON, jsonstring, posiz
Dim SQL, rs
Dim pg
	
jsonstring = FixDatiInput(request.querystring)

If Instr(jsonstring,"json")>0 Then 
  If INSTR(jsonstring,"&_=")>0 Then
   posiz = INSTR(jsonstring,"&_=")
   jsonstring = left(jsonstring,posiz)
   'Response.Write(posiz & "<br>")
   'Response.Write(jsonstring)
   'Response.End
  End If
 
  Set oJSON = New aspJSON
  oJSON.loadJSON(jsonstring)
  PageID = FixNumInt(oJSON.data("PageID"),0)		
  pg = FixNumInt(oJSON.data("pg"),1)	
  Set oJSON = Nothing
Else
  PageID = FixNumInt(Request( "PageID" ),1)
  pg = FixNumInt(Request( "pg" ),1)
End If
'  Response.Write pg & " pg<br>"
'  Response.Write PageID & " PageID<br>" 

'***IMPOSTAZIONI LAYOUT BOX
BoxMax = -1 	'BoxMax = -1 ---> no limiti; in BoxNewsCreaSQL attiva la paginazione
BoxPaging = NewsPaging 		'serve per impostare la paginazione
BoxOrdina = "MenuList"

''*** OPZIONALE: se pagina "ristretta: box a tutta larghezza
'If MenuSxSize>0 AND MenuDxSize>0 Then 
'	BoxColStile = "col-sm-12"
'	BoxStile = "boxhorizontal"
'End If
''*** OPZIONALE // fine
BoxMostra = ""
BoxStile = ""
BoxColStile = "col-xl-3 " & NewsIndex & " col-sm-6"

If errore=0 AND PageID>0 Then 
  ConnectionApri()
  Set rs = Server.CreateObject("ADODB.Recordset")
  '*** raccolgo le informazioni della PageID
  SQL = "SELECT PageCod, CategoriaCOD, AnteprimaStile, StileSub, MenuParent, MenuParent2, MenuSezBoxClass FROM (Pages LEFT JOIN Categoria ON Pages.CategoriaID=Categoria.CategoriaID) LEFT JOIN MenuSezioni ON Pages.MenuPos=MenuSezioni.MenuSezPos WHERE PageID=" & PageID
  rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
  If rs.EOF Then
  	errore = errore + 1
	  TotBox = -1
  Else
    PageCod = rs("PageCod")
    CategoriaCOD = rs("CategoriaCOD")
    SubcatCOD = 0		'da finire quando serve
    StileSub = rs("StileSub")
    MenuParent = rs("MenuParent")
    MenuParent2 = rs("MenuParent2")
    If rs("MenuSezBoxClass")<>"" Then BoxStile = rs("MenuSezBoxClass") 
  End If
  rs.Close
  
  If errore = 0 AND MenuParent>0 Then
	SQL = "SELECT CategoriaCOD, StileSub, MenuSezBoxClass FROM (Pages LEFT JOIN Categoria ON Pages.CategoriaID=Categoria.CategoriaID) LEFT JOIN MenuSezioni ON Pages.MenuPos=MenuSezioni.MenuSezPos WHERE PageID=" & MenuParent
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
	If not rs.EOF Then
	  CategoriaCOD = rs("CategoriaCOD")
	  StileSub = rs("StileSub")
	  If rs("MenuSezBoxClass")<>"" Then BoxStile = rs("MenuSezBoxClass") 
	End If
	rs.Close
  End If
  Set rs = Nothing
 
  Leggicod(PageCod)
  PageLiv = liv
  PageCod1 = cod1
  PageCod2 = cod2
  'If StileSub<>"" Then SezBoxStile = StileSub
  If StileSub<>"" Then BoxStile = StileSub
  SezBoxStile = ""  'non ricordo come gestirlo ???
  CreaLayoutBox ()		' Attenzione! verificare con impostazione sopra
  
   '''*** filtro
  If PageLiv=1 Then 	'seleziono Pages di liv3
	  BoxFiltra = " AND MenuParent=" & PageID & " AND MenuParent2=0" 
  Else				'seleziono Pages di liv2
	  BoxFiltra = " AND MenuParent=" & MenuParent & " AND MenuParent2=" & PageID
  End If
  If opzNewsCalendario = True AND opzNewsFiltraXData=True Then
	  BoxFiltra = BoxFiltra & " AND (datainizio<= Curdate()  AND (datafine>= Curdate()  OR IsNull(datafine)))"
  End If
  '	If TipoUtente=0 Then 
  '		BoxFiltra = BoxFiltra &" AND riservato=" & strFalse
  '	End If
  BoxNewsCreaSQL BoxFiltra, BoxOrdina, PageID, pg
  BoxStart = 0
  BoxStop = TotBox
  Response.write "<div class=""COD"& Left(categoriaCOD,3)&" "& SezBoxStile &"""><ul class=""list-unstyled row flex-container"">"
  FOR Box_i=BoxStart TO BoxStop
	  BoxSkip = Box_i
	  BoxNewsLeggiDati()
	  BoxNewsCreaView()		' definita in FncBox
  Next 
  ConnectionChiudi()
  Response.Write("</ul></div>")	''**  list row
Else
%>
<div class="bd-callout bd-callout-warning">
<h4>Attenzione</h4>
<p>Si è verificato un errore.<br><br>
<% 
If TipoUtente=100 Then
	Response.Write(err.description)
End If 
%>
</p></div>
<% End If ' PageID>0 %>
