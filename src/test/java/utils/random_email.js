function random_email(nameUser) {
  let timestamp = new Date().getTime();
  let random = Math.floor(Math.random() * 10000);
  let name = nameUser || "user";

  return name + "_" + timestamp + "_" + random + "@mail.com";
}