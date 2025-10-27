Feature: Registrar un nuevo usuario
 
  Scenario:
    # Definir variables para el escenario
    * def req = read('classpath:request/req_create_user.json')
    * def name = nameTest
    * def email = emailTest
    
    # Construir el request con datos válidos
    * req.nome = name
    * req.email = email

    # Realizar la solicitud para registrar el usuario
    Given url baseUrl
    And path '/usuarios'
    And request req
    When method POST
    Then status 201

    # Guardar el ID del usuario creado
    * def userId = response._id
    * print 'ID del usuario creado: ' + userId