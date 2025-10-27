Feature: Eliminar un usuario registrado

  Background:
    # Definir variables para todo el feature
    * def pathUrl = '/usuarios'
    
    # Configurar la URL para todos los escenarios
    Given url baseUrl
    And path pathUrl


    @happy_path @users @delete_user @delete_user_01
    Scenario: Test01 - Validar la eliminación exitosa de un usuario registrado
      # Crear un email aleatorio
      * def email = call read('classpath:utils/random_email.js') 'TestDeleteQA'

      # Crear un nuevo usuario para obtener un ID válido
      * def user = call read('classpath:helpers/hp_create_user.feature') { nameTest: 'TestDeleteQA', emailTest: #(email) }
      * def userId = user.userId

      # Enviar la solicitud para eliminar el usuario por su ID
      And path userId
      When method DELETE
      Then status 200

      # Validar el mensaje de confirmación en la respuesta
      And match response ==
      """
      {
        "message": "Registro excluído com sucesso"
      }
      """

      # Intentar buscar el usuario eliminado para confirmar que ya no existe
      And path '/usuarios/' + userId
      When method GET
      Then status 400


    @no_happy_path @users @delete_user @delete_user_02
    Scenario: Test02 - Validar que no se pueda eliminar un usuario con un un carrito de compras activo
      # Crear un nuevo usuario con carrito activo
      * def userDelete = call read('classpath:helpers/hp_create_user_active.feature')
      * def userDeleteId = userDelete.userId
      * def userDeleteCart = userDelete.cartId

      # Enviar la solicitud para eliminar el usuario con carrito activo
      And path userDeleteId
      When method DELETE
      Then status 400

      # Validar el mensaje de error en la respuesta
      And match response ==
      """
      {
        "message": "Não é permitido excluir usuário com carrinho cadastrado",
        "idCarrinho": #(userDeleteCart)
      }
      """


    @no_happy_path @users @delete_user @delete_user_03
    Scenario Outline: Test03 - Validar que no se pueda eliminar un usuario con un ID inválido o inexistente
      # Enviar la solicitud para eliminar el usuario por un ID inválido o inexistente
      And path <invalid_id>
      When method DELETE
      Then status 200

      # Validar el mensaje de error en la respuesta
      And match response ==
      """
      {
        "message": "Nenhum registro excluído"
      }
      """

      Examples:
        | invalid_id            |
        | " "                   |
        | "123456789012345"     |
        | "12345678901234567"   |
        | "mVBhXTEn4qOAtmR0"    |
        | "mVBhXTEn4qOAZmR0"    |
