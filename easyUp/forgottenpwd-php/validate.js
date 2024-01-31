let newPwdVal = "";
let formToSend;

(() => {
  "use strict";
  // Ricerca di tutti i form ai quali voglio attribuire la validazione Bootstrap
  const form = document.getElementById("resetpwdform");

  form.addEventListener(
    "submit",
    (event) => {
      if (!checkValidity(form) || !form.checkValidity()) {
        event.preventDefault();
        event.stopPropagation();
      } else {
        formToSend = form;
        reCAPTCHA_FormValidation(event);
      }
      form.classList.add("was-validated");
    },
    false
  );
})();

function checkValidity(form) {
  let newPwd = form.newPassword.value;
  let newPwdRepeat = form.newPasswordRepeat.value;

  if (!ValidatorsRegExp.pwdRegExp.test(newPwd)) {
    form.newPassword.focus();
    $("#invalid-feedback-newPwd").show();
    return false;
  } else if (newPwdRepeat != newPwd) {
    form.newPasswordRepeat.focus();
    $("#invalid-feedback-newPwdRepeat").show();
    return false;
  } else return true;
}

function reCAPTCHA_FormValidation(event) {
  event.preventDefault();
  grecaptcha.ready(function () {
    grecaptcha
      .execute(client_key, {
        action: "submit",
      })
      .then(function (token) {
        let formData = {
          token: token,
          action: "submit",
        };
        $.post(
          "../reCAPTCHA_v3/reCAPTCHA_validate.php",
          formData,
          function (response) {
            // Distinguo le risposte dal server e agisco di conseguenza
            let res = JSON.parse(response);

            console.log(res);

            if (res) formToSend.submit();
            else window.location.href = "success.html";
          }
        );
      });
  });
}

/* $("#newPassword").on("input", function () {
  newPwdVal = this.value;
  if (ValidatorsRegExp.pwdRegExp.test(this.value) || !this.value) {
    $("#invalid-feedback-newPwd").hide();
    return true;
  } else {
    $("#invalid-feedback-newPwd").show();
    return false;
  }
});

$("#newPasswordRepeat").on("input", function () {
  if (this.value == newPwdVal) {
    $("#invalid-feedback-newPwdRepeat").hide();
    return true;
  } else {
    $("#invalid-feedback-newPwdRepeat").show();
    return false;
  }
});

function confirmForm(form) {
  let newPwd = form.newPassword.value;
  let newPwdRepeat = form.newPasswordRepeat.value;

  if (!ValidatorsRegExp.pwdRegExp.test(newPwd)) {
    form.newPassword.focus();
    $("#invalid-feedback-newPwd").show();
    return false;
  } else if (newPwdRepeat != newPwd) {
    form.newPasswordRepeat.focus();
    $("#invalid-feedback-newPwdRepeat").show();
    return false;
  } else return reCAPTCHA_FormValidation();
}
*/
