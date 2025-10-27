Feature: Listar todos los usuarios registrados

  Background:
    # Definir variables para todo el feature
    * def pathUrl = '/usuarios'
    * def schemaResponseUser = read('classpath:schema/sch_res_find_user.json')

    # Configurar la URL para todos los escenarios
    Given url baseUrl
    And path pathUrl


    @happy_path @users @find_users @find_users_01  
    Scenario: Test01 - Validar que se obtenga la lista todos los usuarios
      # Enviar solicitud para listar usuarios
      When method GET
      Then status 200

      # Validar la estructura de la respuesta  
      And match response == 
      """
      {
        quantidade: '#number',
        usuarios: '##[] schemaResponseUser'
      }
      """


    @happy_path @users @find_users @find_users_02
    Scenario: Test02 - Validar que se muestre la cantidad de usuarios definida en el campo 'quantidade'
      # Enviar solicitud para listar usuarios
      When method GET
      Then status 200

      # Obtener la cantidad de usuarios en la respuesta y el valor del campo 'quantidade'
      * def usuariosLength = response.usuarios.length
      * def quantidade = response.quantidade
      * print 'Cantidad de usuarios en la respuesta: ' + usuariosLength
      * print 'Valor del campo quantidade: ' + quantidade

      # Validar que la cantidad de usuarios en la respuesta coincida con el campo 'quantidade'
      And match usuariosLength == quantidade
