<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncCategorie.asp"-->
<!--#include virtual="/easyAdmin/function/fncLocalita.asp"-->
<%
Dim TestoNews
Dim SettoreDescr, CategoriaDescr, SubcatDescr
Dim SettorePageID, CatPageID, SubCatPageID
Dim PageSEO, PageMetaDescr
Dim NascondiMenuSx, NascondiMenuDx
Dim PagineRiservate
Dim StileCont
Dim SQL, rs, joinSQL
Dim ParamBack
Dim pg, i
Dim strLink

BoxColStile = "col-xl-3 col-lg-4 col-md-6"

CategoriaCOD = "022"
BoxFiltra = BoxFiltra & " AND Categoria.CategoriaCOD='"& CategoriaCOD & "' AND MenuLiv=1"

ConnectionApri()
'************ SETTORI/CATEGORIE
If CategoriaCOD<>CategoriaCODNavPred Then
	TrovaNomeCategoriaFull CategoriaCOD,lang
	TitoloPagina = NomeCategoriaFull
	If SettoreNewsVedi=True Then 
		If len(CategoriaCOD)=3 Then TestoNews = LeggiNews(SettorePageID)
		If len(CategoriaCOD)=6 Then TestoNews = LeggiNews(CatPageID)
		If len(CategoriaCOD)=9 Then TestoNews = LeggiNews(SubCatPageID)
	End If 		''SettoreNewsVedi=True	
End if	''CategoriaCod<>"" AND SettoreNewsVedi=True

'*** conta
BoxConta = ContaNews(BoxFiltra)
BoxMax = NewsPaging
BoxNewsCreaSQL BoxFiltra, BoxOrdina, PageID, pg
'Response.Write SQLBox

'*** Metatag
If PageSEO="" OR IsNull(PageSEO) Then PageSEO = defaultTitle
If len(pageMetaTitle)>20 Then 
	pageMetaTitle = defaultStartTitle & " " & TitoloPagina
Else
	pageMetaTitle = defaultStartTitle & " " & PageSEO & " " & TitoloPagina
End If
pageMetaTitle = RemoveHtmlTag(pageMetaTitle)

If PageMetaDescr="" OR IsNull(PageMetaDescr) Then PageMetaDescr = defaultDescription
'If PageMetaDescr="" OR IsNull(PageMetaDescr) Then PageMetaDescr = PagePreview	
If PageMetaDescr<>"" Then 
	PageMetaDescr = RemoveHtmlTag(PageMetaDescr)
	defaultDescription = PageMetaDescr
End If
defaultDescription = Trim(replace(defaultDescription,vbcrlf," "))
defaultKeywords = defaultDescription		'le keywords sono uguali alla description

'*** PaginaCanonical
PaginaCanonical = CreaLinkCompleto("/" & l(lang) & "/regioni")
'Response.Write(PaginaCanonical)
Redir2PaginaCanonical()
'**** 301 redirect

'**** Menu laterali
If NascondiMenuSx = 1 Then
	ContSize = ContSize + MenuSxSize
	MenuSxSize = 0
End If
If NascondiMenuDx = 1 Then
	ContSize = ContSize + MenuDxSize
	MenuDxSize = 0
End If
%>
<!--#include virtual="/pagine/layout/PageTplStart.asp"-->
<div class="<%= cnfStileGriglia %> clearcont">
  <% 
  If TestoNews<>"" AND IsNull(TestoNews)=False Then

    Response.Write("<section><div class=""page-cont"">")
    Response.Write(TestoNews)
    Response.Write("</div></section>")
  End If								

  If TotBox>=0 Then
    BoxMostra = ""
    If TotBox<=2 Then StileCont = ""
  '	If TotBox=1 Then
  '	  BoxStile = "boxhorizontal"		'non rimuovere: resetta alla scelta di default
  '	  BoxColStile = "col-sm-12"
  '	End If
    CreaLayoutBox ()			'imposta stile box e larghezza colonne
    Response.Write("<section id=""sezione-cont""><ul class=""list-unstyled row flex-container "&StileCont&""">")
    FOR Box_i=0 TO TotBox
      BoxSkip = Box_i
      BoxNewsLeggiDati()
      BoxNewsCreaView()		'scrive il box; definita in fncBox
    NEXT 
    Response.Write("</ul></section>") ''*** anteprimacont
  Else		'BoxCategoria
    If CategoriaCOD<>"" AND CategoriaCOD<>CategoriaCODNavPred Then
      CreaBoxCategoria CategoriaCOD, 1, "min"
    End If
  End If '''TotBox
  %>
</div>
<!--#include virtual="/pagine/layout/PageTplEnd1.asp"-->
<!--#include virtual="/pagine/layout/PageTplEnd2.asp"-->
<% ConnectionChiudi() %>