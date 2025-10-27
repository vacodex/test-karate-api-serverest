Feature: Crear un usuario con carrito activo

  Scenario:
    # Definir variables para el escenario
    * def name = 'TestActiveCart'
    * def email = call read('classpath:utils/random_email.js') name
    * def password = 'test01'

    # Construir el request con datos válidos
    * def reqCreate =
    """
    {
      "nome": #(name),
      "email": #(email),
      "password": #(password),
      "administrador": "true"
    }
    """

    # Configurar la URL para crear el usuario
    Given url baseUrl
    And path '/usuarios'
    And request reqCreate
    When method POST
    Then status 201

    # Guardar el ID del usuario creado
    * def userId = response._id

    # Constuir el request para realizar el login
    * def reqLogin =
    """
    {
      "email": #(email),
      "password": #(password)
    }
    """

    # Realizar la solicitud para iniciar sesión y obtener el token
    Given url baseUrl
    And path '/login'
    And request reqLogin
    When method POST
    Then status 200

    # Guardar el token de autenticación
    * def authToken = response.authorization

    # Crear un nombre de producto unico
    * def productName = 'Mouse ReDragon ' + java.util.UUID.randomUUID()

    # Construir el request para crear un producto
    * def reqProduct =
    """
    {
      "nome": #(productName),
      "preco": 200,
      "descricao": "Mouse Gamer",
      "quantidade": 100
    }
    """

    # Realizar la solicitud para crear un producto
    Given url baseUrl
    And path '/produtos'
    And header Authorization = authToken
    And request reqProduct
    When method POST
    Then status 201

    # Guardar el ID del producto creado
    * def productId = response._id

    # Constuir el request para crear un carrito de compras
    * def reqCarrito =
    """
    {
      "produtos": [
        {
          "idProduto": #(productId),
          "quantidade": 2
        }
      ]
    }
    """

    # Realizar la solicitud para agregar un producto al carrito de compras
    Given url baseUrl
    And path '/carrinhos'
    And header Authorization = authToken
    And request reqCarrito
    When method POST
    Then status 201

    # Guardar el ID del carrito creado
    * def cartId = response._id

    # Imprimir el ID del usuario creado con carrito activo
    * print 'ID del usuario creado con carrito activo: ' + userId