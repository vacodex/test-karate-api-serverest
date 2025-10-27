Feature: Registrar un nuevo usuario con datos válidos

  Background:
    # Definir variables para todo el feature
    * def pathUrl = '/usuarios'
    * def req = read('classpath:request/req_create_user.json')
    * def schemaResponse = read('classpath:schema/sch_res_create_user.json')

    # Configurar la URL para todos los escenarios
    Given url baseUrl
    And path pathUrl


    @happy_path @users @create_user @create_user_01
    Scenario Outline: Test01 - Validar la creación exitosa de un nuevo usuario con datos válidos
      # Crear un email aleatorio
      * def email = call read('classpath:utils/random_email.js') <nome>
      * print 'Email generado: ', email
      
      # Construir el request con datos válidos
      * def reqCreateUser =
      """
      {
        nome: <nome>,
        email: #(email),
        password: <password>,
        administrador: <administrador>
      }
      """

      # Enviar la solicitud para registrar el usuario
      And request reqCreateUser
      When method POST
      Then status 201

      # Validar la respuesta
      And match response == schemaResponse

      # Guardar el ID del usuario creado
      * def userId = response._id
      * print 'ID del usuario creado: ' + userId

      # Consultar el usuario creado para verificar los datos
      And path 'usuarios/' + userId
      When method GET
      Then status 200

      # Validar que se haya almacenado correctamente los datos del usuario creado
      And match response ==
      """
      {
        nome: <nome>,
        email: #(email),
        password: <password>,
        administrador: <administrador>,
        _id: #(userId)
      }
      """

      Examples:
        | nome        | password    | administrador   |
        | "Jose"      | "pass123"   | "true"          |
        | "Antonio"   | "pass456"   | "false"         |


    @no_happy_path @users @create_user @create_user_02
    Scenario Outline: Test02 - Validar que no se permita registrar un usuario con tipos de datos inválidos - Campo <nombre_campo>
      # Construir el request con datos inválidos
      * req.<ruta_campo> = <valor_invalido>

      # Enviar la solicitud para registrar el usuario
      And request req
      When method POST
      Then status 400

      # Validar el mensaje de error en la respuesta
      And match response ==
      """
      {
        <nombre_campo>: <mensaje_error>
      }
      """

      Examples:
        | nombre_campo     | ruta_campo         | valor_invalido    | mensaje_error                               | 
        | "nome"           | nome               | 12345             | "nome deve ser uma string"                  |
        | "nome"           | nome               | true              | "nome deve ser uma string"                  |
        | "email"          | email              | 12345             | "email deve ser uma string"                 |
        | "email"          | email              | false             | "email deve ser uma string"                 |
        | "password"       | password           | 12345             | "password deve ser uma string"              |
        | "password"       | password           | true              | "password deve ser uma string"              |
        | "administrador"  | administrador      | 12345             | "administrador deve ser 'true' ou 'false'"  |
        | "administrador"  | administrador      | false             | "administrador deve ser 'true' ou 'false'"  |


    @no_happy_path @users @create_user @create_user_03
    Scenario Outline: Test03 - Validar que no se permita registrar un usuario con campos obligatorios vacíos - Campo <nombre_campo>
      # Construir el request con campos obligatorios vacíos
      * req.<ruta_campo> = ""

      # Enviar la solicitud para registrar el usuario
      And request req
      When method POST
      Then status 400

      # Validar el mensaje de error en la respuesta
      And match response ==
      """
      {
        <nombre_campo>: <mensaje_error>
      }
      """

      Examples:
        | nombre_campo     | ruta_campo         | mensaje_error                               | 
        | "nome"           | nome               | "nome não pode ficar em branco"              |
        | "email"          | email              | "email não pode ficar em branco"             |
        | "password"       | password           | "password não pode ficar em branco"          |
        | "administrador"  | administrador      | "administrador deve ser 'true' ou 'false'"  |


    @no_happy_path @users @create_user @create_user_04
    Scenario Outline: Test04 - Validar que no se permita registrar un usuario con campos obligatorios no presentes - Campo <nombre_campo>
      # Construir el request con campos obligatorios vacíos
      * remove req.<ruta_campo>

      # Enviar la solicitud para registrar el usuario
      And request req
      When method POST
      Then status 400

      # Validar el mensaje de error en la respuesta
      And match response ==
      """
      {
        <nombre_campo>: <mensaje_error>
      }
      """

      Examples:
        | nombre_campo     | ruta_campo         | mensaje_error                   | 
        | "nome"           | nome               | "nome é obrigatório"            |
        | "email"          | email              | "email é obrigatório"           |
        | "password"       | password           | "password é obrigatório"        |
        | "administrador"  | administrador      | "administrador é obrigatório"   |


    @no_happy_path @users @create_user @create_user_05
    Scenario Outline: Test05 - Validar que no se permita registrar un usuario con datos inválidos - Campo <nombre_campo>
      # Construir el request con campos obligatorios vacíos
      * req.<ruta_campo> = <valor_invalido>

      # Enviar la solicitud para registrar el usuario
      And request req
      When method POST
      Then status 400

      # Validar el mensaje de error en la respuesta
      And match response ==
      """
      {
        <nombre_campo>: <mensaje_error>
      }
      """

      Examples:
        | nombre_campo     | ruta_campo         | valor_invalido            | mensaje_error                               | 
        | "email"          | email              | "correocom"               | "email deve ser um email válido"            |
        | "email"          | email              | "correo@"                 | "email deve ser um email válido"            |
        | "email"          | email              | "@mail.com"               | "email deve ser um email válido"            |
        | "email"          | email              | "correo@.com"             | "email deve ser um email válido"            |
        | "email"          | email              | "correo@mail"             | "email deve ser um email válido"            |
        | "email"          | email              | "correo@@mail.com"        | "email deve ser um email válido"            |
        | "email"          | email              | "correo correo@mail.com"  | "email deve ser um email válido"            |
        | "email"          | email              | ".correo@mail.com"        | "email deve ser um email válido"            |
        | "email"          | email              | "correo@mail,com"         | "email deve ser um email válido"            |
        | "administrador"  | administrador      | "TRUE"                    | "administrador deve ser 'true' ou 'false'"  |
        | "administrador"  | administrador      | "FALSE"                   | "administrador deve ser 'true' ou 'false'"  |
        | "administrador"  | administrador      | "True"                    | "administrador deve ser 'true' ou 'false'"  |
        | "administrador"  | administrador      | "False"                   | "administrador deve ser 'true' ou 'false'"  |


    @no_happy_path @users @create_user @create_user_06
    Scenario: Test06 - Validar que no se permita registrar un usuario con un email ya existente
      # Crear un email aleatorio
      * def email = call read('classpath:utils/random_email.js') 'testuser01'
      * print 'Email generado para usuario existente: ', email

      # Crear un usuario con el email generado
      * call read('classpath:helpers/hp_create_user.feature') { nameTest: 'testuser01', emailTest: #(email) }

      # Construir el request con el email ya existente
      * req.nome = 'testuser02'
      * req.email = email

      # Enviar la solicitud para registrar el usuario
      And request req
      When method POST
      Then status 400

      # Validar el mensaje de error en la respuesta
      And match response ==
      """
      {
        "message": "Este email já está sendo usado"
      }
      """