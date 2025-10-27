Feature: Buscar un usuario por su ID

  Background:
    # Definir variables para todo el feature
    * def pathUrl = '/usuarios'
    * def schemaResponseUser = read('classpath:schema/sch_res_find_user.json')

    # Configurar la URL para todos los escenarios
    Given url baseUrl
    And path pathUrl


    @happy_path @users @find_id_user @find_id_user_01
    Scenario: Test01 - Validar la búsqueda exitosa de un usuario por su ID
      # Crear un email aleatorio
      * def email = call read('classpath:utils/random_email.js') 'TestQA'

      # Crear un nuevo usuario para obtener un ID válido
      * def user = call read('classpath:helpers/hp_create_user.feature') { nameTest: 'TestQA', emailTest: #(email) }
      * def userId = user.userId

      # Enviar la solicitud para buscar el usuario por su ID
      And path userId
      When method GET
      Then status 200

      # Validar la respuesta
      And match response == schemaResponseUser


    @no_happy_path @users @find_id_user @find_id_user_02
    Scenario Outline: Test02 - Validar que no se pueda buscar un usuario con un ID inválido
      # Enviar la solicitud para buscar el usuario por un ID inválido
      And path <invalid_id>
      When method GET
      Then status 400

      # Validar el mensaje de error en la respuesta
      And match response ==
      """
      {
        "id": "id deve ter exatamente 16 caracteres alfanuméricos"
      }
      """

      Examples:
        | invalid_id            |
        | " "                   |
        | "123456789012345"     |
        | "12345678901234567"   |


    @no_happy_path @users @find_id_user @find_id_user_03
    Scenario Outline: Test03 - Validar que no se pueda buscar un usuario con un ID inexistente
      # Enviar la solicitud para buscar el usuario por un ID inexistente
      And path <not_existent_id>
      When method GET
      Then status 400

      # Validar el mensaje de error en la respuesta
      And match response ==
      """
      {
        "message": "Usuário não encontrado"
      }
      """

      Examples:
        | not_existent_id      |
        | "mVBhXTEn4qOAtmR0"   |
        | "mVBhXTEn4qOAZmR0"   |