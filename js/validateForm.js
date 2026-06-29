// File di controllo dei campi e gestione recaptcha
// Last edit: Davide 06/12/2023

let recaptchaLink = "/easyAdmin-php/reCAPTCHA_v3/reCAPTCHA_validate.php";

(() => {
  "use strict";
  // Ricerca di tutti i form ai quali voglio attribuire la validazione Bootstrap
  const forms = document.querySelectorAll(".needs-validation");

  Array.from(forms).forEach((form) => {
    form.addEventListener(
      "submit",
      (event) => {
        if (!checkPwdValidity(form) || !form.checkValidity()) {
          event.preventDefault();
          event.stopPropagation();
        } else {
          formToSend = form;
          //formToSend.submit();
          reCAPTCHA_FormValidation(event);
        }
        form.classList.add("was-validated");
      },
      false
    );
  });
})();

function checkPwdValidity(form) {
  // Variabile formType impostata dalla pagina col form
  // formType 1 per validazione pwd e ripeti pwd
  if (typeof formType === "undefined" || formType === null) {
  } else if (formType == 1) {
    let password = form.password.value;

    if (!ValidatorsRegExp.pwdRegExp.test(password)) {
      form.password.focus();
      $("#invalid-feedback-password").show();
      return false;
    } else $("#invalid-feedback-password").hide();

    let passwordRepeat = form.passwordRepeat.value;

    if (passwordRepeat != password) {
      form.passwordRepeat.focus();
      $("#invalid-feedback-passwordRepeat").show();
      form.passwordRepeat.classList.remove("is-valid");

      return false;
    } else {
      $("#invalid-feedback-passwordRepeat").hide();
      form.passwordRepeat.classList.remove("is-invalid");
    }
  }

  return true;
}

function reCAPTCHA_FormValidation(event) {
  console.log("recaptcha validation");
  event.preventDefault();
  grecaptcha.ready(function () {
    grecaptcha
      .execute(client_key, {
        action: "submit"
      })
      .then(function (token) {
        let formData = {
          token: token,
          action: "submit"
        };
        $.post(recaptchaLink, formData, function (response) {
          console.log(response);
          // Distinguo le risposte dal server e agisco di conseguenza
          let res = JSON.parse(response);
          if (res) formToSend.submit();
          else window.location.href = "error.html";
        });
      });
  });
}

function checkPwd() {
  let password = $("#password");
  let passwordRepeat = $("#passwordRepeat");

  if (
    !ValidatorsRegExp.pwdRegExp.test(password.val()) &&
    password.val() != ""
  ) {
    //$("#password").focus();
    $("#invalid-feedback-password").show();
  } else $("#invalid-feedback-password").hide();
  if (passwordRepeat.val() != password.val()) {
    //$("#passwordRepeat").focus();
    $("#invalid-feedback-passwordRepeat").show();
    passwordRepeat.classList.remove("is-yvalid");
  } else {
    $("#invalid-feedback-passwordRepeat").hide();
    passwordRepeat.classList.remove("is-invalid");
  }
}
