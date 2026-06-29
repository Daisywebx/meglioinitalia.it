<div id="boxcerca-adv">
  <form action="/easyStore/index.asp" method="post" name="BoxCerca" id="BoxCerca">
    <h3>Ricerca Avanzata</h3>
    <div class="fullrow">
      <div class="label"><%= etiCodice %></div>
      <input name="SchCod" type="text" class="bordo" id="SchCod" size="22" value="<%= Request("SchCod") %>" />
    </div>
    <% strSelect_onChange = " onChange=""document.BoxCerca.submit()""" %>
    <div class="fullrow">
      <div class="label" >Contratto&nbsp;&nbsp;</div>
      <select name="SettoreID" <%= strSelect_onChange %>>
        <option value="" <%= selected(SettoreID, "") %>>Tipo Contratto</option>
        <% 
		Liv1Cod = ""
		For yMenu=0 To TotStore 
			If Left(arrStore(0, yMenu),3)<>UCASE(Liv1Cod) Then
			  Liv1Cod = UCASE(Left(arrStore(0, yMenu),3))
			  Liv1Eti = arrStore(1, yMenu)
		%>
        <option value="<%= Liv1Cod %>" <%= selected(SettoreID, Liv1Cod ) %>><%= Liv1Eti %></option>
        <% End If
		Next %>
      </select>
    </div>
    <div class="fullrow">
    <div class="label" >Zona&nbsp;&nbsp;</div>
      <!--include virtual="/easyStore/menu/ZoneListSel.asp"-->
    </div>
    <div class="fullrow">
      <!--#include virtual="/easyStore/menu/MarcheList.asp"-->
    </div>
    <div class="fullrow">
      <div class="label">Superficie&nbsp;m<span class="apice">2</span></div> <span>da:
      <select class="half text" id="MinMq" name="MinMq">
        <option value="0" <%= selected(MinMq, 0) %>>0</option>
        <option value="40" <%= selected(MinMq, 40) %>>40</option>
        <option value="60" <%= selected(MinMq, 60) %>>60</option>
        <option value="80" <%= selected(MinMq, 80) %>>80</option>
        <option value="100" <%= selected(MinMq, 100) %>>100</option>
        <option value="150" <%= selected(MinMq, 150) %>>150</option>
        <option value="200" <%= selected(MinMq, 200) %>>200</option>
        <option value="300" <%= selected(MinMq, 300) %>>300</option>
      </select>&nbsp; &nbsp;a:
      <select class="half2 text" id="MaxMq" name="MaxMq">
        <option value="5000" <%= selected(MaxMq, 5000) %>>No limiti</option>
        <option value="40" <%= selected(MaxMq, 40) %>>40</option>
        <option value="60" <%= selected(MaxMq, 60) %>>60</option>
        <option value="80" <%= selected(MaxMq, 80) %>>80</option>
        <option value="100" <%= selected(MaxMq, 100) %>>100</option>
        <option value="150" <%= selected(MaxMq, 150) %>>150</option>
        <option value="200" <%= selected(MaxMq, 200) %>>200</option>
        <option value="300" <%= selected(MaxMq, 300) %>>300</option>
      </select>
      </span> </div>
    <div class="fullrow">
      <div class="label">Prezzo&nbsp;&#8364; </div><span> da:
      <select class="half text" id="MinPrice" name="MinPrice">
        <option value="0" <%= selected(MinPrice, 0) %>>0</option>
        <option value="50000" <%= selected(MinPrice, 50000) %>>50.000</option>
        <option value="100000" <%= selected(MinPrice, 100000) %>>100.000</option>
        <option value="150000" <%= selected(MinPrice, 150000) %>>150.000</option>
        <option value="200000" <%= selected(MinPrice, 200000) %>>200.000</option>
        <option value="250000" <%= selected(MinPrice, 250000) %>>250.000</option>
        <option value="300000" <%= selected(MinPrice, 300000) %>>300.000</option>
        <option value="350000" <%= selected(MinPrice, 350000) %>>350.000</option>
        <option value="400000" <%= selected(MinPrice, 400000) %>>400.000</option>
        <option value="450000" <%= selected(MinPrice, 450000) %>>450.000</option>
        <option value="500000" <%= selected(MinPrice, 500000) %>>500.000</option>
      </select>&nbsp; &nbsp;a:
      <select class="half2 text" id="MaxPrice" name="MaxPrice">
        <option value="100000000"<%= selected(MaxPrice, 100000000) %>>No limiti</option>
        <option value="50000" <%= selected(MaxPrice, 50.000) %>>50.000</option>
        <option value="100000" <%= selected(MaxPrice, 100000) %>>100.000</option>
        <option value="150000" <%= selected(MaxPrice, 150000) %>>150.000</option>
        <option value="200000" <%= selected(MaxPrice, 200000) %>>200.000</option>
        <option value="250000" <%= selected(MaxPrice, 250000) %>>250.000</option>
        <option value="300000" <%= selected(MaxPrice, 300000) %>>300.000</option>
        <option value="350000" <%= selected(MaxPrice, 350000) %>>350.000</option>
        <option value="400000" <%= selected(MaxPrice, 400000) %>>400.000</option>
        <option value="450000" <%= selected(MaxPrice, 450000) %>>450.000</option>
        <option value="500000" <%= selected(MaxPrice, 500000) %>>500.000</option>
      </select>
      </span></div>
    <div align="center" class="centra"><br />
      <input name="bolCerca" type="hidden" value="1" />
      <button class="btn btn-light" type="button" onClick="clearForm(this.form);">Reset</button>&nbsp;&nbsp;&nbsp;&nbsp;
      <button type="submit" class="btn btn-primary">Cerca</button>
    </div>
  </form>
</div>
