// Tengo conto globalmente del form da inviare per non passarlo di funzione in funzione
let formToSend;

(() => {
  "use strict";
  // Ricerca di tutti i form ai quali voglio attribuire la validazione Bootstrap
  const forms = document.querySelectorAll(".needs-validation");

  // Li ciclo e prevengo l'invio
  Array.from(forms).forEach((form) => {
    form.addEventListener(
      "submit",
      (event) => {
        if (!form.checkValidity()) {
        //if (!validCheckBox(event) || !form.checkValidity()) {
          event.preventDefault();
          event.stopPropagation();
        } else {
          formToSend = form;
          reCAPTCHAvalidation(event);
        }

        form.classList.add("was-validated");
      },
      false
    );
  });
})();

// function validCheckBox(event) {
//   event.preventDefault();

// var email = form.nl_email;
	// var email_reg_exp = /^(([^<>()\[\]\\.,;:\s@"]+(\.[^<>()\[\]\\.,;:\s@"]+)*)|(".+"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$/;

  //   let checkPrivacy = document.getElementsByName("PresaVisione")[0];
//   let checkPrivacyContainer = document.getElementsByClassName("privacy-cont")[0];
  
//   if (!checkPrivacy.checked) {
//     checkPrivacyContainer.classList.add("is-invalid");
//     return false;
//   } else {
//     checkPrivacyContainer.classList.remove("is-invalid");
//     return true;
//   }
//}

function reCAPTCHAvalidation(event) {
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
          "/js/reCAPTCHA/reCaptchaValidate.php",
          formData,
          function (response) {
            // Distinguo le risposte dal server e agisco di conseguenza
            let res = JSON.parse(response);
            console.log(res + " response");
            if (res) sendForm();
            else window.location.href = "/js/reCAPTCHA/error.html";
          }
        );
      });
  });
}

function sendForm() {
  //console.log("SUCCESS");
  formToSend.submit();
}
