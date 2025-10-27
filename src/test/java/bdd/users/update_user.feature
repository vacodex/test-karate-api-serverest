Feature: Actualizar un usuario existente

  Background:
    # Definir variables para todo el feature
    * def pathUrl = '/usuarios'
    * def req = read('classpath:request/req_create_user.json')
    * def schemaResponseCreate = read('classpath:schema/sch_res_create_user.json')

    # Crear un email aleatorio
    * def email = callonce read('classpath:utils/random_email.js') 'TestQA'

    # Crear un usuario para actualizar
    * def user = callonce read('classpath:helpers/hp_create_user.feature') { nameTest: 'TestQA', emailTest: #(email) }
    * def userActId = user.userId

    # Configurar la URL para todos los escenarios
    Given url baseUrl
    And path pathUrl


    @happy_path @users @update_user @update_user_01
    Scenario: Test01 - Validar la actualización exitosa de un usuario existente identificado por su ID
      # Crear un email aleatorio para la actualización
      * def newEmail = call read('classpath:utils/random_email.js') 'UpdatedQA' 

      # Construir el request para actualizar con datos válidos
      * def reqUpdate =
      """
      {
        "nome": "UpdatedQA",
        "email": #(newEmail),
        "password": "updatedPass01",
        "administrador": "false"
      }
      """

      # Realizar la solicitud para actualizar el usuario
      And path userActId
      And request reqUpdate
      When method PUT
      Then status 200

      # Validar la respuesta de la actualización
      And match response == 
      """
      {
        "message": "Registro alterado com sucesso"
      }
      """

      # Consultar el usuario actualizado para verificar los datos
      And path 'usuarios/' + userActId
      When method GET
      Then status 200
      
      # Validar que se hayan actualizado correctamente los datos del usuario
      And match response ==
      """
      {
        nome: "UpdatedQA",
        email: #(newEmail),
        password: "updatedPass01",
        administrador: "false",
        _id: #(userActId)
      }
      """


    @no_happy_path @users @update_user @update_user_02
    Scenario Outline: Test02 - Validar que no se permita actualizar un usuario con tipos de datos inválidos - Campo <nombre_campo>
      # Construir el request con datos inválidos
      * req.<ruta_campo> = <valor_invalido>

      # Enviar la solicitud para registrar el usuario
      And path userActId
      And request req
      When method PUT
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


    @no_happy_path @users @update_user @update_user_03
    Scenario Outline: Test03 - Validar que no se permita actualizar un usuario con campos obligatorios vacíos - Campo <nombre_campo>
      # Construir el request con campos obligatorios vacíos
      * req.<ruta_campo> = ""

      # Enviar la solicitud para registrar el usuario
      And path userActId
      And request req
      When method PUT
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


    @no_happy_path @users @update_user @update_user_04
    Scenario Outline: Test04 - Validar que no se permita actualizar un usuario con campos obligatorios no presentes - Campo <nombre_campo>
      # Construir el request con campos obligatorios vacíos
      * remove req.<ruta_campo>

      # Enviar la solicitud para registrar el usuario
      And path userActId
      And request req
      When method PUT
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


    @no_happy_path @users @update_user @update_user_05
    Scenario Outline: Test05 - Validar que no se permita actualizar un usuario con datos inválidos - Campo <nombre_campo>
      # Construir el request con campos obligatorios vacíos
      * req.<ruta_campo> = <valor_invalido>

      # Enviar la solicitud para registrar el usuario
      And path userActId
      And request req
      When method PUT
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


    @no_happy_path @users @update_user @update_user_06
    Scenario: Test06 - Validar que no se permita registrar un usuario con un email ya existente
      # Crear un email aleatorio
      * def otherEmail = call read('classpath:utils/random_email.js') 'otherUser01'
      * print 'Email generado para usuario existente: ', otherEmail

      # Crear un usuario con el email generado
      * call read('classpath:helpers/hp_create_user.feature') { nameTest: 'otherUser01', emailTest: #(otherEmail) }

      # Construir el request con el email ya existente
      * req.nome = 'updateUser01'
      * req.email = otherEmail

      # Enviar la solicitud para registrar el usuario
      And path userActId
      And request req
      When method PUT
      Then status 400

      # Validar el mensaje de error en la respuesta
      And match response ==
      """
      {
        "message": "Este email já está sendo usado"
      }
      """


    @happy_path @users @update_user @update_user_07
    Scenario Outline: Test07 - Validar que se registre un nuevo usuario al intentar actualizar un usuario con un ID inválido o inexistente
      # Construir el request para actualizar con datos válidos
      * def newEmail = call read('classpath:utils/random_email.js') 'UpdatedInvalidQA'
      * req.email = newEmail
      * req.nome = 'UpdatedInvalidQA'
      
      # Enviar la solicitud para actualizar el usuario inválido
      And path <invalid_id>
      And request req
      When method PUT
      Then status 201

      # Validar el mensaje de error en la respuesta
      And match response == schemaResponseCreate

      Examples:
        | invalid_id            |
        | " "                   |
        | "123456789012345"     |
        | "12345678901234567"   |
        | "mVBhXTEn4qOAtmR0"    |
        | "mVBhXTEn4qOAZmR0"    |
