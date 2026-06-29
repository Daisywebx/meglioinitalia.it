// Form and client-side reCAPTCHA v3 validation
// Last edit: 20/07/2022

/* 
Steps:

 - Input validation
 - Check if dropzone is not empty
 - reCAPTCHA v3 validation
 - Input values upload
 - Dropzone files upload
 */

// Global reference of the form to send
let formToSend;

(() => {
  "use strict";
  // Search for all the forms with the specified class
  const forms = document.querySelectorAll(".needs-validation");

  // Li ciclo e prevengo l'invio
  Array.from(forms).forEach((form) => {
    form.addEventListener(
      "submit",
      (event) => {
        // Bootstrap default validation
        if (!form.checkValidity()) {
          event.preventDefault();
          event.stopPropagation();
        } else {
          formToSend = form;
          // Start recaptcha validation if dropzone is not empty
          if (dropzoneIsActive == true) {
            if (dropzoneFilesCount(event) == true) reCAPTCHAvalidation();
            else {
              event.preventDefault();
              event.stopPropagation();
            }
          } else reCAPTCHAvalidation();
        }
        form.classList.add("was-validated");
      },
      false
    );
  });
})();

function reCAPTCHAvalidation() {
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
        $.post("validateReCaptcha.php", formData, function (response) {
          // Handle server response to send or prevent form sending
          let res = JSON.parse(response);
          if (res == true) sendForm();
          else window.location.href = "error.php";
        });
      });
  });
}

function sendForm() {
  // Serialize form to send it via ajax
  let formValues = $("#inputForm").serialize();

  $.post("processForm.php", formValues, function (response) {
    // Handle server response to send or prevent form sending
    let res = JSON.parse(response);
    if (res == true) {
      if (dropzoneIsActive == true) sendDropzoneFiles();
      else window.location.href = "success.php?status=true";
    } else window.location.href = "error.php";
  });
}
