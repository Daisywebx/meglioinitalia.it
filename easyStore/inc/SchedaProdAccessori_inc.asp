<% 
SUB CreaTabAccessori(nSchedaID) 
  Dim rowProdottoID, rowSchedaID, rowCOD, rowFoto
  Dim arrAccessori, totAccessori
  Dim PrezzoVisibile, PrezzoVisibileRiga, ShoppingCart, ShoppingCartRiga
  Dim ProdGiacenza, ProdGiacenzaVerifica, ProdFuoriProduzione
  Dim ProdDisponibilita, ProdDisponibilitaSel
  Dim SQL, rs, JoinSQL, selectSQL
  Dim ProdMinOrd, ProdMaxOrd, ProdUM
  Dim AzioneProdCart
  Dim MostraIntestazioneTab 			'intestazione di tabella (SchedaProd_inc.asp)
  Dim i, i_prod
  Dim MsgProdDisp

  MostraIntestazioneTab = True
  ShoppingCart = False	
	If TipoUtente>=eSUtentePrezzoVedi AND (TipoUtente>=eSUtenteSchedeRis OR SchRiservato="0") Then
    PrezzoVisibile = True			
  Else
    PrezzoVisibile = False	
  End If
  If ProdPrezzoVedi = False Then PrezzoVisibile=False		'sospensione prezzi da configurazione
  If modCommerce=True AND CommerceStop=False AND TipoUtente>=eSUtenteCart AND PrezzoVisibile=True Then ShoppingCart = True	

'** Test Aldersoft
If modCommerce=True AND TipoUtente=100 AND PrezzoVisibile=True Then ShoppingCart=True	

  '*** JoinSQL
  joinSQL = "(catschederelaz LEFT JOIN CatSchede ON catschederelaz.RelazID = CatSchede.SchedaID) LEFT JOIN CatProdotti ON CatSchede.SchedaID = CatProdotti.SchedaID"
  'joinSQL = "(" & joinSQL & ") LEFT JOIN CatMisure ON CatMisure.MisureID = CatSchede.MisureID"
  If ProdFototExtra=True Then
    joinSQL = "(" & joinSQL & ") LEFT JOIN FotoExtra ON CatProdotti.FotoExtraID = FotoExtra.FotoExtraID"
  End If
  If CnfStoreCategorieMulti = True  Then
	  JoinSQL = "(" & JoinSQL & ") LEFT JOIN CatSchedexCategoria ON CatSchede.SchedaID = CatSchedexCategoria.SchedaID"
  End If
  JoinSQL = "(" & JoinSQL & ") LEFT JOIN SottoCategoria ON " & CnfCategorieTbl & ".SubcatID = SottoCategoria.SubcatID"
  JoinSQL = "(" & JoinSQL & ") LEFT JOIN Categoria ON " & CnfCategorieTbl & ".CategoriaID = Categoria.CategoriaID"
  JoinSQL = "Settore RIGHT JOIN (" & JoinSQL & ") ON Categoria.SettoreID = Settore.SettoreID"
  '*** selectSQL
  selectSQL = " WHERE Settore.SettoreVisibilita=1"
  selectSQL = selectSQL & " AND CatVisibilita=1"
  selectSQL = selectSQL & " AND (SubCatVisibilita=1 OR IsNull(SubCatVisibilita))"
  selectSQL = selectSQL & " AND CatSchede.SchVisibile='1'"
  selectSQL = selectSQL & " AND (SchDataFine>=Curdate() OR IsNull(SchDataFine))"

  Set rs = Server.CreateObject("ADODB.Recordset")
  SQL = "SELECT CatSchede.SchedaID, CatSchede.SchFotoM, CatProdotti.ProdottoID, CatProdotti.ProdCOD, CatProdotti.ProdNome"& LangArea & ", CatProdotti.ProdPrezzo, CatProdotti.ProdSconto, CatProdotti.ProdIva, CatProdotti.ProdListino1, CatProdotti.ProdListino2, CatProdotti.ProdListino3, CatProdotti.ProdSconto1, CatProdotti.ProdSconto2, CatProdotti.ProdSconto3, ProdDisponibilita, ProdMinOrd, ProdMaxOrd, ProdNonScontabile"
  If ProdFototExtra=True Then ' - 14
    SQL = SQL & ", FotoExtra.FotoM"
  End If
  If ProdDataVedi=True Then
    SQL = SQL & ", ProdData1, ProdData2"
  End If
  'If opzMisure=True Then
   ' SQL = SQL & ", CatProdotti.ProdMisure, CatMisure.MisNome"&LangArea&", CatMisure.MisUnita, CatMisure.MisNPar"
  'End If
  '*** Info Extra
  'SQL = SQL & ", CatProdotti.ProdMinord, CatProdotti.ProdMaxOrd , CatProdotti.ProdGiacenza, ProdGiacenzaVerifica, ProdFuoriProduzione, CatProdotti.ProdUM, CatProdotti.ProdMinord, CatProdotti.ProdNum1, CatProdotti.ProdNum2, CatProdotti.ProdNum3, CatProdotti.ProdTxt1, CatProdotti.ProdTxt2, CatProdotti.ProdTxt3, CatProdotti.ProdBool1, CatProdotti.ProdBool2, CatProdotti.ProdBool3"
  SQL = SQL & " FROM " & joinSQL & selectSQL & " AND catschederelaz.Tipo='2' AND catschederelaz.SchedaID= "& nSchedaID & " AND ProdVisibile='1'"
  SQL = SQL & " ORDER BY CatProdotti.SchedaID, ProdList, ProdNome" & LangArea
  'Response.Write(SQL)
  'Response.End
  rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
  If not rs.EOF Then
    arrAccessori = rs.GetRows()
    totAccessori = cdbl(ubound(arrAccessori, 2))
  Else
    totAccessori = -1
  End If	
  rs.Close
  Set rs = Nothing
  
  If totAccessori>=0 Then 
  %><div class="heading text-center"><h4><%= etiSchedeAccessori %></h4></div>
      <div id="accessori-cont" class="no-table-xs">

      
        <table class="table table-dettagli">
          <% If MostraIntestazioneTab=True Then %>
            <thead>
              <tr>
                <th width="80" class="d-none d-sm-table-cell"><%'= etiFoto %></th>
                <% If ProdCodVedi=True AND TipoUtente=999 Then  %>
                <th class="d-none d-sm-table-cell"><%= etiCodice %></th>
                <% End If %>
                <th width="50%"><%= EtiProdotto %></th>
                <% If ProdDataVedi=True Then %>
                <th class="d-none d-sm-table-cell"><%= LData %></th>
                <% End If '***ProdDataVedi %>
                <% If opzColore>0 AND opzColore<3 AND SchColore<>"" Then %>
                <th class="d-none d-sm-table-cell"><%= etiColore %></th>
                <% End If '*** opzColore%>
                <% If opzTaglie=True Then  %>
                <th class="d-none d-sm-table-cell"><%= LTaglie %></th>
                <% End If'*** opzTaglie %>
                <% If PrezzoVisibile=True Then %>
                <th class="text-center"><%= etiPrezzo %> </th>
                <% End If %>
                <% If opzListaAcquisti = True Then %>
                <th class="d-none d-sm-table-cell"><%= etiLista %></th>
                <% End If '***opzListaAcquisti %>
                 <% If ShoppingCart=True Then %>
                <th class="text-center"><%= lquantita %></th>
        
                <% End If '** ShoppingCart%>
              </tr>
            </thead>
          <% End If  %>
          <tbody>
            <% 'INIZIO DELLA VISUALIZZAZIONE DEI PRODOTTI
              For i_prod = 0 to totAccessori  
                  rowSchedaID = arrAccessori(0,i_prod)
                  rowFoto = eSImgPerc & "thumb/" & arrAccessori(1,i_prod)
                  rowProdottoID = arrAccessori(2,i_prod)
                  rowCOD = arrAccessori(3,i_prod)
                  RigaEti = arrAccessori(4,i_prod)
                  If ProdFototExtra=True Then 
                      If arrAccessori(18,i_prod)<>"" Then rowFoto = eSIcoPerc & arrAccessori(18,i_prod)
                  End If	'ProdFototExtra
                  ProdPrezzo = arrAccessori(5,i_prod)
                  ProdSconto = arrAccessori(6,i_prod)
                  ProdIva = arrAccessori(7,i_prod)
                  ProdListino1 = arrAccessori(8,i_prod)
                  ProdListino2 = arrAccessori(9,i_prod)
                  ProdListino3 = arrAccessori(10,i_prod)
                  ProdListino1Sconto = arrAccessori(11,i_prod)
                  ProdListino2Sconto = arrAccessori(12,i_prod)
                  ProdListino3Sconto = arrAccessori(13,i_prod)
                  ProdDisponibilitaSel = arrAccessori(14,i_prod)
                  ' If opzMisure=True AND MisureID>0 Then
                  '     If rs("ProdMisure")<>"" Then
                  '       arrMisureVal = split(rs("ProdMisure"),"|",-1,1)
                  '       arrMisureEti = split(rs("MisNome"& lang),"|",-1,1)
                  '       arrMisureUnita = split(rs("MisUnita"& lang),"|",-1,1)
                  '     End If
                  ' End If
                  ' ProdUM = rs("ProdUM")
                  ' ProdGiacenza = rs("ProdGiacenza")
                  ' ProdGiacenzaVerifica = rs("ProdGiacenzaVerifica")
                  ' ProdFuoriProduzione = rs("ProdFuoriProduzione")
                  ProdMinOrd = arrAccessori(15,i_prod)
                  ' If IsNull(ProdMinOrd) OR ProdMinOrd="" OR ProdMinOrd=0 Then
                       ProdMinOrd=1
                  ' End If		
                  ProdMaxOrd = arrAccessori(16,i_prod)
                  If ProdMaxOrd = 0 Then ProdMaxOrd = 100
                  ProdNonScontabile = arrAccessori(17,i_prod)
                  ' For i=1 to 3
                  '     ProdTxt(i) = rs("ProdTxt" & i)
                  '     ProdNum(i) = rs("ProdNum" & i)
                  ' Next
                  ' If ProdDataVedi=True Then
                  '   ProdDataInizio = rs("ProdData1")
                  '   ProdDataFine = rs("ProdData2")
                  ' End If
                  
                  '*** visibilità prezzi e carrello
                  ShoppingCartRiga = ShoppingCart		' carrello attivo in base a impostaz. generale
                  PrezzoVisibileRiga = PrezzoVisibile	' visibilità prezzo riga in base a impostaz. generale
                  'Response.Write ProdPrezzo
                  MostraPrezzoProdotto()
                  
                  If FixDecimal4Calc(prezzopub,-1)>0 Then	
                      If ShoppingCart=True Then ShoppingCartRiga = True 'solo se condizione generale è True
                  Else
                      ShoppingCartRiga = False
                      PrezzoVisibileRiga = False
                  End If
                  
                  If opzProdGiacenza=True Then		
                      If ProdGiacenza>0 OR ProdGiacenzaVerifica=False Then
                          If ShoppingCart=True Then ShoppingCartRiga = True 'solo se condizione generale è True
                      Else
                        ShoppingCartRiga = False
                        If ProdFuoriProduzione="1" Then
                          MsgProdDisp = "<span class=""text-muted""><strong>"& etiEsaurito &"</strong></span>"
                        Else
                          MsgProdDisp = "<span class=""text-muted""><strong>"& etiRiassortimento &"</strong></span>"
                        End If	'ProdFuoriProduzione
                      End If 
                  End If
                  If ProdDisponibilitaSel>GiacenzaMaxStatusAcquistabile AND opzChiediInfoxProdDisponibilita=True Then 
                      AzioneProdCart = "/easyStore/Contatti.asp"
                  Else
                      AzioneProdCart="/easyCommerce/CartAgg.asp"
                  End If 	''ProdNum(1)>1
            ''*** creo la select per le taglie disponibili (solo con gestione magazzino)
            'If opzTaglie=True AND OpzMagazzino=True Then
            '	SchTaglie = ""
            '	TotTaglieSelect = 0
            'For i=0 to TotTaglie
              'If arrTaglie(0,i)=ProdottoID Then
                  'SchTaglie = SchTaglie & "|" & arrTaglie(1,i)
                  'TotTaglieSelect = TotTaglieSelect + 1
                'End If
            'Next
          'End If	'opzTaglie
      %>
      <form name="shop<%= rowProdottoID %>" id="shop<%= rowProdottoID %>" method="post" action="<%= AzioneProdCart %>">
            <tr>
              <td width="60" class="d-none d-lg-table-cell"><a href="/easyStore/SchedeVedi.asp?SchedaID=<%= rowSchedaID %>"><img src="<%= rowFoto %>" alt="<%= RigaEti %>" class="img-fluid"></a></td>
              <% If ProdCodVedi=True AND TipoUtente=999 Then  %>
              <td class="d-none d-sm-table-cell"><%= rowCOD %></td>
              <% End If  %>
              <td class="nomeriga"><a class="link-dark" href="/easyStore/SchedeVedi.asp?SchedaID=<%= rowSchedaID %>"><div class="border border-secondary rounded-pill"><%= rowCOD %>  &nbsp; <%= RigaEti %></a></div>
               </td>
              <% If ProdDataVedi=True Then %>
              <td class="d-none d-sm-table-cell"><% If ProdDataInizio <> "" Then %>
                <span class="info">dal</span> <%= ProdDataInizio %> &nbsp;&nbsp;
                <% End If %>
                <% If ProdDataFine <> "" Then %>
                <span class="info">al</span> <%= ProdDataFine %>
                <% End If %></td>
              <% End If 'ProdDataVedi %>
              <% If opzColore>0 AND opzColore<3 AND SchColore<>"" Then %>
              <td class="d-none d-sm-table-cell" ><% If SchColore<>"" Then
                '** conto i colori
                      arrRecordsColor = split(SchColore,"|",-1,1)
                      SchColoreTot = Ubound(arrRecordsColor)
                      If SchColoreTot>0 Then
                          CreaSelect "RigaNote", SchColore, ""	'EtiScegliColore
                      Else
                          SchColore =  replace(SchColore,"|","")
                          Response.Write(SchColore)
                      End If
                  End If	' SchColore<>""  %></td>
              <% End If '*** opzColore%>
              <% If opzTaglie=True Then %>
              <td class="d-none d-sm-table-cell" ><% If len(SchTaglie)>0 Then %>
                <% CreaSelect "RigaNote", SchTaglie, "" 'EtiScegliTaglia %>
                <% End If '* len(SchTaglie) %></td>
              <% End If ''opzTaglie %>
              <% 
              If PrezzoVisibile=True Then ' prezzo visibile x scheda %>
              <td class="text-center" ><% If PrezzoVisibileRiga=True Then %>
                <span class="prodprezzo"><%= euro(PrezzoPub) %> €</span><span class="float-right"><%= MostraProdInCarrello(rowProdottoID) %></span><% If ListinoBase>0 AND ListinoBase<>PrezzoPub Then %><br>
                <span class="barrato"><%= etiPrezzoListino %>&nbsp;<%= Euro(ListinoBase) %>&nbsp;&#8364;</span><% End If %></td>
                <% If TipoUtente>= eSUtentePrezzoScorporato AND TipoUtente=999 Then %><td valign="bottom" class="text-right" ><a href="#" title="<%= LPercIVA %>&nbsp;<%= ProdIva %>% (<%= Euro(PrezzoIVAImporto) %>&nbsp;&#8364;) - <%= LImponibile %> &nbsp;<%= Euro(PrezzoImponibile) %>&nbsp;&#8364;"><span class="fas fa-info"></span></a><% End If 'TipoUtente>eSUtentePrezzoScorporato %> </td>
              <% End If 'PrezzoVisibileRiga>0 %>
             
              <% End If ' prezzo visibile x scheda'%>
              
              <% If opzListaAcquisti = True Then %>
              <td class="text-center"><button type="button" class="btn btn-sm btn-light" onClick="CartToDesideri(<%= rowProdottoID %>)" ><span class="fas fa-heart"></span></button></td>
              <% End If ''opzListaAcquisti %>
              <% 
                  If ShoppingCartRiga=True Then  'condizione particolare riga %>
              <td class="text-center">
            <% If ProdMinord>1 Then 'select %>
            <select class="form-select" name="qta" >
              <% For i=ProdMinord to ProdMaxOrd %>
              <option value="<%= i %>"><%= i %></option>
              <% Next %>
            </select>
          <% Else %>
            <% If TipoUtente<999 Then 'pulsanti + e -%>
              <div style="display:inline-block;">

                <div data-id="acc<%= rowProdottoID %>" class="input-group input-qta">
                  
                  <div class="input-group-prepend">
                    <button type="button" data-way="down" data-min="<%= ProdMinOrd %>" data-max="<%= ProdMaxOrd %>" class="btn minus-btn"><i class="fa fa-minus"></i></button>
                  </div>
                  <input type="text" id="qacc<%= rowProdottoID %>" class="form-control qty_input" value="<%= ProdMinOrd %>" min="<%= ProdMinOrd %>" max="<%= ProdMaxOrd %>" step="1">
                  <div class="input-group-prepend">
                    <button class="btn plus-btn" type="button" data-way="up" data-min="<%= ProdMinOrd %>" data-max="<%= ProdMaxOrd %>" ><i class="fa fa-plus"></i></button>
                  </div>


                </div>
                <input id="qtaacc<%= rowProdottoID %>" class="form-conrol" name="qta" type="hidden" value="<%= ProdMinOrd %>">
                
              </div>
            <% Else 'campo numerico semplice %>
              <input type="number" min="<%= ProdMinOrd %>" <% If ProdMaxOrd>0 Then %>max="<%= ProdMaxOrd %>" <% End If %> step="1" value="<%=  ProdMinOrd%>" class="form-control shop-quantita" name="qta"> &nbsp;<%= ProdUM %>
            <% End If %>
        <% End If 'ProdMinord %>

              </td>
              <td class="text-center ">
              <% If ProdDisponibilitaSel>GiacenzaMaxStatusAcquistabile AND opzChiediInfoxProdDisponibilita=True Then %>
                <input name="VarNome" type="hidden" value="<%= VarNome %>" />
                  <input name="SettoreNome" type="hidden" value="<%= SettoreNome %>" />
                  <input name="CategoriaNome" type="hidden" value="<%= CategoriaNome %>" />
                  <input name="SchedaTitolo" type="hidden" value="<%= SchNome %>" />
                  <input name="SchedaIco" type="hidden" value="<%= SchedaIco %>" />
                  <input name="ProdottoNome" type="hidden" value="<%= RigaEti %>" />
                  <input name="ProdottoPrezzo" type="hidden" value="<%= Prezzo %>" />
                  <button class="btn btn-sm btn-warning" type="submit" title="<%= BtnProcediOrdine %>">
                  <span class="fas fa-envelope"></span>
                  </button>
              <% Else %>
                  <button class="btn btn-outline-primary btn-pill" type="submit"><span title="<%= btnAddCart %>" data-bs-toggle="tooltip" class="fas fa-shopping-cart hidden"></span> <%= ucase(lcompra) %></button> 
              <% End If ''ProdDisponibilitaSel %>
      
                
                <input name="CategoriaCOD" type="hidden" value="<%= CategoriaCOD %>">
                <input name="SchedaID" type="hidden" value="<%= SchedaID %>">
                <input name="ProdottoID" type="hidden" value="<%= rowProdottoID %>"></td>
              <% Else 'ShoppingCartRiga %>
              <% If opzListaAcquisti = True Then %>
              <td><button type="button" class="btn btn-sm btn-success" onClick="CartToDesideri(<%= rowProdottoID %>)" ><span class="fas fa-heart"></span></button></td>
              <% End If %>
              <td colspan="3"><% If MsgProdDisp<>"" Then %>
                <%= MsgProdDisp %>
              <% End If %></td>
              <% End If 'ShoppingCartRiga = True 
                    %>
            </tr>
          </form>
          <% 
            Next
              %>
            </tbody>
        </table>
      </div>
  <%


    End If 	'MostraRigheProd = True
END SUB

CreaTabAccessori(SchedaID) 
%>
