<!--#include virtual="/easyUp/marquee_inc.asp"-->
<% 
If bolMarquee = True Then 
	Dim arrMarquee, i_marque
	arrMarquee = split(Marquee,"<br />")
%>
<div class="marquee">
  <ul>
    <% For i_marque=0 to UBOUND(arrMarquee) %>
    <li><%= arrMarquee(i_marque) %></li>
    <% Next %>
  </ul>
</div>
<% End If %>