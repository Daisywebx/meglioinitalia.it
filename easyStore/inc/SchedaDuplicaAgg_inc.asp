<% 
If errore=0 Then  
  '''*** Creo sql contaRighe da duplicare per ogni tabella 
  Sub CreoSqlContaRighe()
	  SqlContaXTbl = "SELECT count("&IDTblDuplica&") as conta"
	  SqlContaXTbl = SqlContaXTbl & " FROM "&NomeTblDuplica&""
	  SqlContaXTbl = SqlContaXTbl & " WHERE SchedaID=" & SchedaID
  End Sub
   
  '' Creo sql InserisciRighe da duplicare per ogni tabella 
  Sub CreoSqlInserisciRighe()
	  SqlInsertXTbl = "INSERT INTO "&NomeTblDuplica&" (`SchedaID`, "& SelectCampixDuplica &")"
	  SqlInsertXTbl = SqlInsertXTbl & " SELECT "&  SchedaID_duplicato & ", " & SelectCampixDuplica
	  SqlInsertXTbl = SqlInsertXTbl & " FROM "&NomeTblDuplica&" Where "&NomeTblDuplica&".SchedaID=" & SchedaID
  End Sub

  'If opzDuplicazioni=True AND bolDuplicaScheda="1" Then SchNomeVal= EtiDuplicato & " " & SchNomeVal
  Dim SchedaID_duplicato, SelectCampixDuplica
  Dim SqlContaXTbl, SqlInsertXTbl
  Dim NomeTblDuplica, IDTblDuplica
  Dim duplicaCampiStr, duplicaCong
  
  '****Duplicazioni schede e relative tbl
  NomeTblDuplica = ""
  IDTblDuplica = ""
  SelectCampixDuplica = ""
  SqlContaXTbl = ""
  SqlInsertXTbl = ""

  DuplicaCampiStr = Replace(FncElencoNomeCampi("CatSchede"),"SchedaID,","")
  SQL = "INSERT INTO CatSchede("& DuplicaCampiStr &") SELECT " & DuplicaCampiStr & " FROM CatSchede WHERE SchedaID=" & SchedaID
  Connection.Execute SQL
  
  SQL = "SELECT @@identity"
  rs.Open SQL, Connection
  SchedaID_duplicato = rs(0)
  rs.Close
  
  SQL = "UPDATE CatSchede SET SchNome"& LangAreaPred&"=Concat_ws(' ', '"& etiDuplicato&"', SchNome"& LangAreaPred&"), SchVisibile='0' WHERE SchedaID=" & SchedaID_duplicato
  Connection.Execute SQL
  
  '***Multicategoria
  If cnfStoreCategorieMulti = True Then
    IDTblDuplica = "ID"
	NomeTblDuplica = "catschedexcategoria"
	CreoSqlContaRighe()
  
	SQL = SqlContaXTbl
	rs.Open SQL, Connection
	conta = cdbl(rs("conta"))
	rs.close
   
	SelectCampixDuplica = "`CategoriaID`, `SubcatID`, `SchList`"
	CreoSqlInserisciRighe()
	' Response.Write(SqlInsertXTbl & "<br><br>")
	rs.Open SqlInsertXTbl, Connection
  End If
  
  '' Duplicazione varie info scheda!! Aggiornamenti e inserimenti di: Prodotti, foto, filtri, allegati 
  If opzDuplicaProdotti=True AND Request("DuplicaProdotti")="1" Then 
      IDTblDuplica = "ProdottoID"
      NomeTblDuplica = "CatProdotti"
	  CreoSqlContaRighe()

      SQL = SqlContaXTbl
      rs.Open SQL, Connection
      conta = cdbl(rs("conta"))
      rs.close
     
	  SelectCampixDuplica = "`FotoExtraID`, `ProdCod`, `ProdNome_it`, `ProdNome_en`, `ProdNome_de`, `ProdNome_fr`, `ProdPrezzo`, `ProdIva`, `ProdSconto`, `ProdPrezzoScheda`, `ProdPrezzoScontato`, `ProdListino1`, `ProdSconto1`, `ProdListino2`, `ProdSconto2`, `ProdListino3`, `ProdSconto3`, `ProdMisure`, `ProdMinord`, `ProdMaxOrd`, `ProdGiacenza`, ProdGiacenzaVerifica, ProdFuoriProduzione, `ProdDisponibilita`, `ProdFsped`, `ProdUM`, `ProdTipoTrasporto`, `ProdList`, `ProdNum1`, `ProdNum2`, `ProdNum3`, `ProdTxt1`, `ProdTxt2`, `ProdTxt3`, `ProdBool1`, `ProdBool2`, `ProdBool3`, `ProdDataMod`, `ProdDataIns`, `ProdVisibile`"
          
     CreoSqlInserisciRighe()
	  ' Response.Write(SqlInsertXTbl & "<br><br>")
	  rs.Open SqlInsertXTbl, Connection
  End if	''opzDuplicaProdotti = True
  
  If opzDuplicaImg = True AND Request("DuplicaImg")="1" Then 
      IDTblDuplica = "FotoExtraID"
      NomeTblDuplica = "FotoExtra"
      SelectCampixDuplica = "`FotoDataMod`, `Foto`, `FotoM`, `FotoT_it`, `FotoT_en`, `FotoD_it`, `FotoD_en`, `FotoT_fr`, `FotoD_fr`, `FotoT_de`, `FotoD_de`, `FotoList`, `EventiID`, `PageID`, `FotoW`, `FotoH`, `FotoPosInit`, `FotoPausedTime`, `FotoZoom`, `FotoZoomW`, `FotoZoomH`, `FotoVisibile`, `FotoGruppo`, `FotoUrl`, `FotoUrlTarget`, `FotoClassSpecial`"
      CreoSqlContaRighe()
      
      SQL = SqlContaXTbl
      rs.Open SQL, Connection
      conta = cdbl(rs("conta"))
      rs.close
      
      If conta>0 Then
          CreoSqlInserisciRighe()
          ' Response.Write(SqlInsertXTbl & "<br><br>")
          rs.Open SqlInsertXTbl, Connection
      End If
  End if	''opzDuplicaImg = True

  
  If opzDuplicaModelli = True AND Request("DuplicaModelli")="1" Then 
      IDTblDuplica = "ID"
      NomeTblDuplica = "catschedexmodelli"
      SelectCampixDuplica = "`ModelloID`, `List`"
      CreoSqlContaRighe()

      SQL = SqlContaXTbl
      rs.Open SQL, Connection
      conta = cdbl(rs("conta"))
      rs.close
      
      If conta>0 Then
          CreoSqlInserisciRighe()
          ' Response.Write(SqlInsertXTbl & "<br><br>")
		  rs.Open SqlInsertXTbl, Connection
      End If
  End if
  
  If opzDuplicaInfoAggiuntive = True AND Request("DuplicaInfoAggiuntive")="1" Then 
      IDTblDuplica = "ID"
      NomeTblDuplica = "catcustom"
	  SelectCampixDuplica = ""
	  duplicaCong = ""
      For i=1 to LangMax
		If eval("lang"& i)= True Then
			SelectCampixDuplica = SelectCampixDuplica & duplicaCong & " Txt1"& suffix(i) &", Txt2"& suffix(i)&", Txt3"& suffix(i)&", Txt4"& suffix(i)&", Txt5"& suffix(i)&", Txt6"& suffix(i)
			duplicaCong = ","
	  	End If
	  Next
      CreoSqlContaRighe()

      SQL = SqlContaXTbl
      rs.Open SQL, Connection
      conta = cdbl(rs("conta"))
      rs.close
      
      If conta>0 Then
          CreoSqlInserisciRighe()
		  ' Response.Write(SqlInsertXTbl & "<br><br>")
          rs.Open SqlInsertXTbl, Connection
      End If
  End if
  
  If opzDuplicaAllegati=True AND Request("DuplicaAllegati")="1" Then 
      IDTblDuplica = "ID"
      NomeTblDuplica = "tbldocumentiRelaz"
      SelectCampixDuplica = "`DocumentoID`, `CategoriaCOD`, `PageID`, `EventiID`, `PortaleID`, `MappaCoordID`"
      CreoSqlContaRighe()

      SQL = SqlContaXTbl
      rs.Open SQL, Connection
      conta = cdbl(rs("conta"))
      rs.close
     ' Response.Write(conta & "***********")
      If conta>0 Then
          CreoSqlInserisciRighe()
		  ' Response.Write(SqlInsertXTbl & "<br><br>")
          rs.Open SqlInsertXTbl, Connection
      End If
  End if
End If  '' errore=0  

'Response.End
%>
