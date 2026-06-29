<form method="post" name="FrmSelezionaSchede" id="FrmSelezionaSchede">
  <input name="Paramback" type="hidden" value="pg=<%= pg %><%= strLink %>" />
  <div class="table-responsive">
    <table width="100%" cellspacing="1" align="center" cellpadding="1" class="table">
      <tr>
        <td width="40" align="center" ><a href="#" data-bs-toggle="tooltip" title="<strong>ATTENZIONE !!!</strong><br>Cancellazione multipla" onClick="javascript:CancellazMultipla();"><i class="fas fa-trash-alt fa-2x rosso"></i></a></td>
        <% If icoAdmin = True Then  %>
        <th align="center"><%= etiIcona %></th>
        <% End If %>
        <th><%= FncIcoOrdina("SchNome"&LangArea,"Nome scheda", "t") %></th>
        <th colspan="<%= ColR1+ ABS(ColR2-ColR1) %>" class="text-center"><%= EtiAzioni %></th>
      </tr>
      <%
'Visualizza elenco
'SELECT CASE cnfIcoStore
'  CASE "IcoSquare", "IcoRect", "IcoThumb"
'  percIco = eSImgPerc & replace(cnfIcoStore,"Ico","") & "/"
'  CASE Else
'  percIco = eSIcoPerc
'End SELECT
percIco = eSImgPerc & "thumb/"
WHILE NOT rs.EOF AND rowCount < StorePaging
	rowCount = rowCount + 1
	SchedaID = rs("SchedaID")
	CategoriaCOD = rs("Categoria"& extDB)
	NomeCategoriaFull = rs("SettoreNome" & LangAreaPred ) & " - " & rs("CatNome" & LangAreaPred )
	If CnfStoreCategorieLivMax=3 Then	
		If rs("SubCatNome"& LangAreaPred)<>"" Then NomeCategoriaFull = NomeCategoriaFull & " - " & rs("SubCatNome"& LangAreaPred)
	End If
	SchNome = rs("SchNome" & LangAreaPred)
	'If rs("SchCod")<>"" Then
	'	SchNome = rs("SchCod") & " " & SchNome
    'End If 
	If StoreOpzMappa=True Then 
		MappaCoordID = rs("MappaCoordID")
		CoordLat = rs("CoordLat")
		CoordLng = rs("CoordLng")
		If CoordLat<>"" AND CoordLng<>"" AND MappaCoordID<>""  Then 
			PuntoCoordinate="True"
		Else
			PuntoCoordinate=""
		End If
    End If
	SchIco = percIco & rs("SchFotoM")
	If bolEsisteImg(SchIco)=false Then
		SchIco = "/easyAdmin/common/images/spacer.gif"
	End If
	SchPrezzo = FixDecimal4Calc(rs("SchPrezzo"),2)
	SchSconto = FixDecimal4Calc(rs("SchSconto"),2)
	If SchPrezzo>0 AND SchSconto>0 Then SchPrezzoScontato = CalcolaScontato(SchPrezzo, SchSconto)
	SchClassSpecial = rs("SchClassSpecial")
	'strLinkVisibilita = ParamPagina(strlink,"visibilita")
	strLinkVisibilita = replace(strlink,"visibilita=","visibilitasel=")
	If strLinkVisibilita<>"" Then
		strLinkVisibilita = replace(strLinkVisibilita,"?","&")
	End If
	If left(CategoriaCOD,3)=opzModelliCategoriaCOD OR opzModelliCategoriaCOD=0 Then	'categoria dei Ricambi/Accessori
		strDisabled = ""
	Else
		strDisabled = " disabled"
	End If
'	If (rowCount MOD 2)<> 0 Then
'		bg = "bg2"
'	Else
'		bg = "bg1"
'	End If
	bg = ""
	If SchedaID=SchedaIDsel OR SchedaID=Request("SchedaID") Then bg = "class=""bg-success text-dark bg-opacity-10"""
	If opzStoreCommenti = True Then TotaleCommenti = ContaCommentixID(SchedaID,2)
	PageHit = rs("Hit")
	PageHitMobile = rs("HitMobile")
	%>
      <tr <%= bg %>>
        <td class="bg-danger text-center"><% If Cint(TipoUtente)>=90 OR clng(IDutente) = rs("AnagraficaID") Then %>
          <input type="checkbox" name="CBCancellaz" value="<%=SchedaID%>" title="Cancella Scheda" />
          <% Else %>
          &nbsp;
          <% End If %></td>

        
        <% If opzmodelli=True  Then %>
        <% End If %>
        <% If SchDataVedi = True Then %>
        <td class="text-center"><input name="CBOffer" type="checkbox" <%= strDisabled %> title="<%= etiOfferteATempo %>" value="<%=SchedaID%>" /></td>
        <% End If %>
        <% If icoAdmin =True Then %>
        <td class="text-center" ><a href="/easyStore/SchedeVedi.asp?VediAdmin=1&amp;SchedaID=<%=SchedaID%>" target="_blank"><img src="<%= SchIco %>" alt="<%= SchNome%>" title="<%= SchNome%>" class="img-fluid" /></a></td>
        <% End If 'icoAdmin = True%>
        <td><a href="/easyStore/SchedeVedi.asp?VediAdmin=1&amp;SchedaID=<%= SchedaID %>" target="_blank"> <strong><%= SchNome %></strong> </a>
          <% If CategoriaCOD="" OR CnfStoreCategorieMulti=True Then %>
          <br />
          <em><%= NomeCategoriaFull %></em>
          <% End If %>
          <% If SchPrezzo>0 Then %>
          <br />
          <% If rs("SchRigheTot")>1 Then Response.write("a partire da ") %>
          <% If SchClassSpecial=bolTrue Then %>
          <div title="Sono presenti prodotti con <%= etiSpedizioneSpeciale %>" data-bs-toggle="tooltip" class="float-end"><i class="bi bi-truck fa-lg rosso"></i></div>
          <% 'Else %>
          
          <!--<div title="Spedizione standard" data-bs-toggle="tooltip" class="float-end"><i class="bi bi-truck fa-lg grigio"></i></div>-->
          
          <% End If %>
          <% If SchSconto>0 Then %>
          <strong><%= Euro(SchPrezzoScontato) %> &#8364;</strong> (<%= Euro(SchPrezzo) %> &#8364; - sconto <%= SchSconto %>%)
          <% Else %>
          <%= Euro(SchPrezzo) %> &#8364;
          <% End If 'SchSconto>0 %>
          <% End If 'SchPrezzo%></td>
        <td width="50" class="text-center"><a href="/easyStore/SchedeMod.asp?SchedaID=<%=SchedaID%>&amp;pg=<%= pg %><%= strLink %>" data-bs-toggle="tooltip" title="<%= etiModifica %>"><i class="bi bi-pen fa-lg link-dark"></i></a></td>
        <% If SchMultiProd=True Then %>
        <td width="50" class="text-center" ><a href="/easyStore/ProdMod.asp?SchedaID=<%=SchedaID%>&amp;pg=<%= pg %><%= strLink %>" data-bs-toggle="tooltip" title="<%= etiSchedaRighe %>"><i class="bi bi-card-list fa-lg link-dark"></i> </a></td>
        <% End If %>
        <% If opzTabCustom=True Then %>
        <td width="50" align="center"  ><a href="custom/CstMod.asp?SchedaID=<%= SchedaID %>&amp;pg=<%= pg %><%= strLink %>" title="<%= etiCustom %>"><i class="fas fa-info-circle fa-lg link-dark"></i></a></td>
        <% End If %>
        <% If StoreOpzMappa=True Then %>
        <td width="50" align="center"   ><a href="/easyStore/MappaCoordVerify.asp?SchedaID=<%=SchedaID%>&amp;CoordID=<%= MappaCoordID %>&amp;ModuloID=<%= ModuloID %>&amp;pg=<%= pg %><%= strLink %>" data-bs-toggle="tooltip" title="<%= etiCoordinate %>">
          <% If PuntoCoordinate="" OR IsNull(PuntoCoordinate) Then %>
          <i class="bi bi-pin-map fa-lg grigio"></i>
          <% Else %>
          <i class="bi bi-pin-map fa-lg link-dark"></i>
          <% End If %>
          </a></td>
        <% End If %>
        <td width="50" align="center"    ><a href="<%= linkFoto %><%=SchedaID%>&amp;pg=<%= pg %><%= strLink %>" data-bs-toggle="tooltip" title="<%= etiImmagini %>">
          <% 'If StoreFotoMax>0 Then %>
          <i class="bi bi-camera fa-lg link-dark"></i>
          <% 'Else %>
          <!-- <i class="bi bi-camera fa-lg grigio"></i>-->
          <% 'End If %>
          </a></td>
        <% If opzAllegati>0 Then %>
        <td width="50" align="center"  ><a href="/easyStore/SchedeAllegati.asp?SchedaID=<%= SchedaID %>&amp;titolo=<%= SchNome %>" data-bs-toggle="tooltip" title="<%= EtiAllegati %> (<%= rs("SchAllegatiTot") %>)">
          <% If rs("SchAllegatiTot")=0 OR IsNull(rs("SchAllegatiTot")) Then %>
          <% 'If rs("TotAllegati")=0 Then %>
          <i class="bi bi-paperclip fa-lg grigio"></i>
          <% Else %>
          <i class="bi bi-paperclip fa-lg link-dark"></i>
          <% End If  %>
          </a></td>
        <% End If 'opzallegati %>
        <% If opzStoreCommenti = True Then %>
        <td width="50" align="center"  ><% If TotaleCommenti=-1 Then %>
          <i class="bi bi-chat-right-quote-o fa-lg grigio"></i>
          <% Else %>
          <a href="/easyUsers/commenti/CommentiElencoRedaz.asp?SchedaID=<%= SchedaID %>&amp;ModuloID=<%= ModuloID %>" data-bs-toggle="tooltip" title="<%= etiCommenti %>"><i class="bi bi-chat-right-quote-o fa-lg grigio"></i></a>
          <% End If %></td>
        <% End If 'opzStoreCommenti %>
        <% If opzElencoSchedeMail=True OR cnfStoreTipo=1 Then 'immobiliari %>
        <td width="50"   ><a href="/easyStore/InfoEmailSend.asp?SchedaID=<%= SchedaID %>&amp;pg=<%= pg %><%=strlink%>" title="Invia mail" data-bs-toggle="tooltip"><i class="bi-send-fill fa-lg link-dark"></i> </a></td>
        <% End If 'opzElencoSchedeMail %>
        <% If ColR1<ColR2 Then %>
        <td colspan="<%=ColR2-ColR1 %>" >&nbsp;</td>
        <% End If %>
      </tr>
      <% rs.MoveNext
WEND %>
    </table>
  </div>
  <!--//table-responsive-->
</form>
