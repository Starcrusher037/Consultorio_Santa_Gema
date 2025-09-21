CREATE TABLE region (
    id_region NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nom_region    VARCHAR2(50) NOT NULL,
    CONSTRAINT uk_nombre_unico UNIQUE(nom_region)
);


CREATE TABLE ciudad (
    id_ciudad NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nom_ciudad    VARCHAR2(50) NOT NULL,
    id_region NUMBER NOT NULL,
    CONSTRAINT fk_ciudad_region FOREIGN KEY (id_region )REFERENCES region(id_region)
);

CREATE TABLE comuna (
    id_comuna NUMBER GENERATED ALWAYS AS IDENTITY START WITH 1101 PRIMARY KEY,
    nom_comuna VARCHAR2(50) NOT NULL,
    id_ciudad NUMBER NOT NULL,
    CONSTRAINT fk_comuna_ciudad FOREIGN KEY (id_ciudad) REFERENCES ciudad (id_ciudad)
);
     
CREATE TABLE paciente (
    rut_pac  NUMBER(8) NOT NULL,
    dv_pac  CHAR(1) NOT NULL ,
    nombre  VARCHAR2(50) NOT NULL,
    s_nombre  VARCHAR2(50),   
    apellido  VARCHAR2(50) NOT NULL,
    edad NUMBER(3) NOT NULL,
    telefono  VARCHAR2(12),
    direccion  VARCHAR2(50),
    id_comuna  NUMBER NOT NULL,
    PRIMARY KEY (rut_pac,dv_pac),
    CONSTRAINT fk_comuna_paciente FOREIGN KEY (id_comuna) REFERENCES comuna(id_comuna),
    CONSTRAINT ck_dv_pac CHECK (dv_pac IN ('0','1','2','3','4','5','6','7','8','9','K')),
    CONSTRAINT ck_rango_edad CHECK (edad >= 0 AND edad < 120)
);


CREATE TABLE especialidad (
    id_especialidad NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nom_especialidad VARCHAR2(40) NOT NULL,
    CONSTRAINT uk_nom_especialidad UNIQUE (nom_especialidad)
);


CREATE TABLE medico (
    rut_med   NUMBER(8) NOT NULL,
    dv_med    CHAR(1) NOT NULL,
    nombre_medico    VARCHAR2(50) NOT NULL,
    snom_med VARCHAR2(50),
    p_ap_medico  VARCHAR2(50) NOT NULL,
    s_ap_medico VARCHAR(50),
    telefono  VARCHAR2(12) NOT NULL,
    id_especialidad NUMBER NOT NULL,
    CONSTRAINT fk_especialidad_medico FOREIGN KEY (id_especialidad)REFERENCES especialidad(id_especialidad),
    PRIMARY KEY (rut_med, dv_med),
    CONSTRAINT uk_tel_medico UNIQUE (telefono),
    CONSTRAINT ck_dv_med CHECK (dv_med IN ('0','1','2','3','4','5','6','7','8','9','K'))
);


CREATE TABLE digitador (
    rut_digitador  NUMBER(8) NOT NULL,
    dv_digitador  CHAR(1) NOT NULL,
    nom_digitador  VARCHAR2(50) NOT NULL,
    apellido_digit  VARCHAR2(50),
    PRIMARY KEY (rut_digitador, dv_digitador),
    CONSTRAINT ck_dv_dig CHECK (dv_digitador IN ('0','1','2','3','4','5','6','7','8','9','K'))
);


CREATE TABLE diagnostico (
    id_diagnostico NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nom_diagnostico VARCHAR2(150) NOT NULL
);


CREATE TABLE tipo_receta (
    id_tipo    NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre_tipo VARCHAR2(9) NOT NULL,
    CONSTRAINT ck_nom_tipo_rec CHECK (nombre_tipo IN ('digital','magistral','retenida','general'))
);

CREATE TABLE medicamento (
    id_medicamento NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nom_medicam VARCHAR2(50) NOT NULL,
    dosis_recomendada VARCHAR2(30),
    stock_disponible NUMBER DEFAULT 0 CHECK (stock_disponible >= 0),
    tipo_medicamento VARCHAR2(8),
    CONSTRAINT uk_nom_medicam UNIQUE (nom_medicam),
    CONSTRAINT ck_tipo_medicam CHECK (tipo_medicamento IN ('generico','original'))
);


CREATE TABLE receta (
    id_receta     NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    fecha_emision DATE NOT NULL,
    fecha_venc    DATE,
    observaciones VARCHAR2(300),
    id_tipo_receta NUMBER NOT NULL,
    CONSTRAINT fk_tipo_rec_rec FOREIGN KEY (id_tipo_receta)REFERENCES tipo_receta(id_tipo),
    rut_pac       NUMBER(8) NOT NULL,
    dv_pac        CHAR(1) NOT NULL,
    rut_med       NUMBER(8) NOT NULL,
    dv_med        CHAR(1) NOT NULL,
    rut_digitador NUMBER(8) NOT NULL,
    dv_digitador  CHAR(1) NOT NULL,
    id_diagnostico NUMBER NOT NULL,
    CONSTRAINT fk_diag_receta FOREIGN KEY (id_diagnostico) REFERENCES diagnostico(id_diagnostico),
    CONSTRAINT fk_receta_pac FOREIGN KEY (rut_pac, dv_pac) REFERENCES paciente(rut_pac, dv_pac),
    CONSTRAINT fk_receta_med FOREIGN KEY (rut_med, dv_med) REFERENCES medico(rut_med, dv_med),
    CONSTRAINT fk_receta_dig FOREIGN KEY (rut_digitador, dv_digitador) REFERENCES digitador(rut_digitador, dv_digitador)
);


CREATE TABLE dosis (
    id_dosis      NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_receta     NUMBER NOT NULL,
    id_medicamento NUMBER NOT NULL,
    cantidad      NUMBER DEFAULT 1 CHECK (cantidad > 0),
    descripcion_dosis VARCHAR2(150),
    CONSTRAINT fk_medicamento_dosis FOREIGN KEY (id_medicamento)REFERENCES medicamento(id_medicamento),
    CONSTRAINT fk_receta_dosis FOREIGN KEY (id_receta)REFERENCES receta(id_receta) ON DELETE CASCADE,
    UNIQUE (id_receta, id_medicamento)
);


CREATE TABLE banco (
    id_banco NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre_banco VARCHAR2(50) NOT NULL
);


CREATE TABLE pago (
    id_pago    NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_receta  NUMBER NOT NULL,
    fecha_pago DATE DEFAULT SYSDATE NOT NULL,
    monto NUMBER(12,2) NOT NULL CHECK (monto >= 0),
    metodo_pago VARCHAR2(50) NOT NULL,
    id_banco   NUMBER NOT NULL,
    CONSTRAINT fk_banco_pago FOREIGN KEY (id_banco) REFERENCES banco(id_banco),
    CONSTRAINT fk_receta_pago FOREIGN KEY (id_receta)REFERENCES receta(id_receta) ON DELETE CASCADE
);

--CASO 2
ALTER TABLE medicamento ADD precio_unitario NUMBER 
CONSTRAINT ck_precio_producto CHECK (precio_unitario >999 AND precio_unitario < 2000000);


ALTER TABLE pago MODIFY metodo_pago VARCHAR2(13);

ALTER TABLE pago ADD
CONSTRAINT ck_forma_pago CHECK (metodo_pago IN ('efectivo','tarjeta','transferencia'));


ALTER TABLE paciente DROP CONSTRAINT ck_rango_edad;
ALTER TABLE paciente DROP COLUMN edad;
ALTER TABLE paciente ADD fecha_nac DATE  NOT NULL;

