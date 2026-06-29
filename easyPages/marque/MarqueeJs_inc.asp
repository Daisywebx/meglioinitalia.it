<% If bolMarquee = True Then %>
<script src="/js/jquery.marquee.min.js"></script>
<script>
$(document).ready(function(){
$('.marquee').marquee({
    //speed in milliseconds of the marquee
    duration: 25000,
    //gap in pixels between the tickers
    gap: 50,
    //time in milliseconds before the marquee will start animating
    delayBeforeStart: 0,
    direction: 'left',
    duplicated: true
});

});   
</script>
<% End If %>
