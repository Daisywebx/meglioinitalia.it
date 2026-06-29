<script src="/js/bootstrap/js/bootstrap.bundle.min.js"></script>
<script src="/js/jquery/jquery.min.js"></script>
<?php if ($cnfJsAdvFormLib == true) { ?>
  <script src="https://code.jquery.com/ui/1.13.1/jquery-ui.min.js" integrity="sha256-eTyxS0rkjpLEo16uXTS0uVCS4815lc40K2iVpWDvdSY=" crossorigin="anonymous"></script>
  <script src="/js/scrollbar/js/jquery.mCustomScrollbar.concat.min.js"></script>
  <script src="/js/DatePicker/jquery.ui.datepicker-it.js"></script>
<?php } ?>
<script>
  let activeLang = '<?= $activeLangTLD ?>';
  let cnfJsAdvFormLib = <?= $cnfJsAdvFormLib ?>;
  let strJavascriptOnInit = '';
  $(() => {
    $("#sidebar").mCustomScrollbar({
      theme: "minimal"
    });
    $('#dismiss, .overlay').on('click', function() {
      $('#sidebar').removeClass('active');
      $('.overlay').fadeOut();
    });
    $('#sidebarCollapse').on('click', function() {
      $('#sidebar').addClass('active');
      $('.overlay').fadeIn();
      $('.collapse.in').toggleClass('in');
      $('a[aria-expanded=true]').attr('aria-expanded', 'false');
    });
    const tooltipTriggerList = [].slice.call(
      document.querySelectorAll('[data-bs-toggle="tooltip"]'),
    );
    const tooltipList = tooltipTriggerList.map((tooltipTriggerEl) => {
      return new bootstrap.Tooltip(tooltipTriggerEl, {
        html: true,
        //container: 'body',
        //customClass: 'aldertooltip'
      });
    });
    if (cnfJsAdvFormLib == true) {
      $(".datepicker").datepicker($.datepicker.regional[activeLang]);
    }
  });
</script>