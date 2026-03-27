document.getElementById("portfolioForm").addEventListener("submit", function(e) {
  e.preventDefault();

  const firstName = document.getElementById("firstName").value;
  const lastName = document.getElementById("lastName").value;
  const dob = document.getElementById("dob").value;
  const email = document.getElementById("email").value;
  const mobile = document.getElementById("mobile").value;

  document.getElementById("output").innerHTML = `
    <h3>Submitted Details</h3>
    <p><b>Name:</b> ${firstName} ${lastName}</p>
    <p><b>DOB:</b> ${dob}</p>
    <p><b>Email:</b> ${email}</p>
    <p><b>Mobile:</b> ${mobile}</p>
  `;
});