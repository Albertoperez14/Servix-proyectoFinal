CREATE DATABASE IF NOT EXISTS servix_nueva
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE servix_nueva;

CREATE TABLE restaurante (
    id_restaurante INT NOT NULL AUTO_INCREMENT,
    nombre VARCHAR(100) NOT NULL,
    direccion VARCHAR(200),
    telefono VARCHAR(20),
    descripcion VARCHAR(255),
    tipo_cocina VARCHAR(80),
    imagen_url VARCHAR(500),
    PRIMARY KEY (id_restaurante)
) ENGINE=InnoDB;

CREATE TABLE trabajador (
    id_trabajador INT NOT NULL AUTO_INCREMENT,
    nombre VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL,
    contrasena VARCHAR(255) NOT NULL,
    rol ENUM('administrador', 'camarero', 'cocina') NOT NULL,
    estado ENUM('activo', 'baja') NOT NULL DEFAULT 'activo',
    id_restaurante INT NOT NULL,
    PRIMARY KEY (id_trabajador),
    UNIQUE (email),
    CONSTRAINT fk_trabajador_restaurante FOREIGN KEY (id_restaurante)
        REFERENCES restaurante (id_restaurante) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE cliente (
    id_cliente INT NOT NULL AUTO_INCREMENT,
    nombre VARCHAR(100) NOT NULL,
    apellidos VARCHAR(150) NOT NULL,
    email VARCHAR(150) NOT NULL,
    contrasena VARCHAR(255) NOT NULL,
    imagen_url VARCHAR(500),
    PRIMARY KEY (id_cliente),
    UNIQUE (email)
) ENGINE=InnoDB;

CREATE TABLE mesa (
    id_mesa INT NOT NULL AUTO_INCREMENT,
    numero INT NOT NULL,
    capacidad INT NOT NULL,
    estado ENUM('libre', 'ocupada', 'reservada', 'pendiente_limpieza') NOT NULL DEFAULT 'libre',
    activa BOOLEAN NOT NULL DEFAULT TRUE,
    id_restaurante INT NOT NULL,
    PRIMARY KEY (id_mesa),
    UNIQUE (id_restaurante, numero),
    CONSTRAINT fk_mesa_restaurante FOREIGN KEY (id_restaurante)
        REFERENCES restaurante (id_restaurante) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_mesa_numero CHECK (numero > 0),
    CONSTRAINT chk_mesa_capacidad CHECK (capacidad > 0),
    CONSTRAINT chk_mesa_activa CHECK (activa IN (0, 1))
) ENGINE=InnoDB;

CREATE TABLE producto (
    id_producto INT NOT NULL AUTO_INCREMENT,
    nombre VARCHAR(100) NOT NULL,
    descripcion VARCHAR(255),
    precio DECIMAL(6,2) NOT NULL,
    categoria VARCHAR(80) NOT NULL,
    imagen_url VARCHAR(500),
    disponible BOOLEAN NOT NULL DEFAULT TRUE,
    retirado BOOLEAN NOT NULL DEFAULT FALSE,
    id_restaurante INT NOT NULL,
    PRIMARY KEY (id_producto),
    CONSTRAINT fk_producto_restaurante FOREIGN KEY (id_restaurante)
        REFERENCES restaurante (id_restaurante) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_producto_precio CHECK (precio > 0),
    CONSTRAINT chk_producto_categoria CHECK (CHAR_LENGTH(TRIM(categoria)) > 0),
    CONSTRAINT chk_producto_disponible CHECK (disponible IN (0, 1)),
    CONSTRAINT chk_producto_retirado CHECK (retirado IN (0, 1)),
    INDEX idx_producto_carta (id_restaurante, retirado, categoria)
) ENGINE=InnoDB;

CREATE TABLE pedido (
    id_pedido INT NOT NULL AUTO_INCREMENT,
    fecha_hora DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    estado ENUM('borrador', 'pendiente', 'en_preparacion', 'listo', 'entregado') NOT NULL DEFAULT 'borrador',
    id_cliente INT NULL,
    id_restaurante INT NOT NULL,
    PRIMARY KEY (id_pedido),
    CONSTRAINT fk_pedido_restaurante FOREIGN KEY (id_restaurante)
        REFERENCES restaurante (id_restaurante) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_pedido_cliente FOREIGN KEY (id_cliente)
        REFERENCES cliente (id_cliente) ON DELETE RESTRICT ON UPDATE CASCADE,
    INDEX idx_pedido_estado (estado),
    INDEX idx_pedido_fecha (fecha_hora)
) ENGINE=InnoDB;

CREATE TABLE pedido_mesa (
    id_pedido INT NOT NULL,
    id_mesa INT NOT NULL,
    id_camarero INT NOT NULL,
    PRIMARY KEY (id_pedido),
    CONSTRAINT fk_pedido_mesa_pedido FOREIGN KEY (id_pedido)
        REFERENCES pedido (id_pedido) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_pedido_mesa_mesa FOREIGN KEY (id_mesa)
        REFERENCES mesa (id_mesa) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_pedido_mesa_camarero FOREIGN KEY (id_camarero)
        REFERENCES trabajador (id_trabajador) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE detalle_pedido (
    id_detalle INT NOT NULL AUTO_INCREMENT,
    id_pedido INT NOT NULL,
    id_producto INT NOT NULL,
    cantidad INT NOT NULL DEFAULT 1,
    precio_unitario DECIMAL(6,2) NOT NULL,
    nombre_producto VARCHAR(100) NOT NULL,
    observaciones VARCHAR(500),
    alerta_alergia VARCHAR(255),
    PRIMARY KEY (id_detalle),
    CONSTRAINT fk_detalle_pedido FOREIGN KEY (id_pedido)
        REFERENCES pedido (id_pedido) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_detalle_producto FOREIGN KEY (id_producto)
        REFERENCES producto (id_producto) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_detalle_cantidad CHECK (cantidad > 0),
    CONSTRAINT chk_detalle_precio CHECK (precio_unitario > 0)
) ENGINE=InnoDB;

CREATE TABLE historial_estado (
    id_historial INT NOT NULL AUTO_INCREMENT,
    id_pedido INT NOT NULL,
    id_trabajador INT NULL,
    estado ENUM('borrador', 'pendiente', 'en_preparacion', 'listo', 'entregado') NOT NULL,
    fecha_hora DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id_historial),
    CONSTRAINT fk_historial_pedido FOREIGN KEY (id_pedido)
        REFERENCES pedido (id_pedido) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_historial_trabajador FOREIGN KEY (id_trabajador)
        REFERENCES trabajador (id_trabajador) ON DELETE RESTRICT ON UPDATE CASCADE,
    INDEX idx_historial_pedido_fecha (id_pedido, fecha_hora)
) ENGINE=InnoDB;

CREATE TABLE pago (
    id_pago INT NOT NULL AUTO_INCREMENT,
    id_pedido INT NOT NULL,
    importe DECIMAL(8,2) NOT NULL,
    metodo ENUM('efectivo', 'tarjeta') NOT NULL,
    fecha_hora DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id_pago),
    CONSTRAINT fk_pago_pedido FOREIGN KEY (id_pedido)
        REFERENCES pedido (id_pedido) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT chk_pago_importe CHECK (importe > 0)
) ENGINE=InnoDB;
