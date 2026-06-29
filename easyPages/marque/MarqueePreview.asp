<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<% 
Const bolMarquee = True
%>
<!doctype html>
<html>
<head>
<meta charset="utf-8">
<title>Anteprima testo scorrevole</title>
<link rel="stylesheet" type="text/css" href="/Pagine/css/stile.css">
<style>
.marquee {
    width: 100%;
    overflow: hidden;
    background-color: #fdc933;
    padding: 10px 0;
    /*position: absolute;
    bottom: 0;*/
}
.marquee ul, .marquee ul li {
    list-style: none !important;
    margin: 0 !important;
    /* padding: 0 !important; */
    display: inline;
    /* height: 30px; */
    width: 100%;
    padding: 0 50px;
    font-size: 26px;
    font-size: 3.0vh;
    font-weight: bold;
}
</style>
</head>

<body>
<!--#include virtual="/easyPages/marque/MarqueeText_inc.asp"-->
<script src="/js/jquery/jquery.min.js"></script>
<script src="/js/jquery-util/jquery.easing-1.3.min.js"></script>
<!--#include virtual="/easyPages/marque/MarqueeJs_inc.asp"-->
</body>
</html>
