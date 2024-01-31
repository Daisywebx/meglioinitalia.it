var delayTimer;

function checkAvailability() {
  const username = $("#username").val();
  if (!username) $("#loaderIcon").hide();
  else $("#loaderIcon").show();

  clearTimeout(delayTimer);

  $("#user-availability-status").hide();

  delayTimer = setTimeout(function () {
    if (username) {
      jQuery.ajax({
        url: "signup.php?action=validUserCheck",
        data: "username=" + $("#username").val(),
        type: "POST",

        success: function (data) {
          let response = JSON.parse(data);
          //console.log(response.res);
          if (JSON.parse(response.res) == true)
            $("#user-availability-status").css({ color: "green" });
          else if (JSON.parse(response.res) == false)
            $("#user-availability-status").css({ color: "red" });

          $("#user-availability-status").html(response.msg);
          $("#user-availability-status").show();
          $("#loaderIcon").hide();
        },
        error: function () {},
      });
    } else {
      if ($("#user-availability-status").is(":visible"))
        $("#user-availability-status").hide();
      $("#loaderIcon").hide();
    }
  }, 500);
}
