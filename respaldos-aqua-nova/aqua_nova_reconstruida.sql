--
-- PostgreSQL database dump
--

\restrict b78oYpj76w6BgYZddQciKjwUiMlSLj7Ogwt8twqu2tx75U62iaL5whJ7KlVQKeG

-- Dumped from database version 18.4
-- Dumped by pg_dump version 18.4

-- Started on 2026-11-17 20:46:48

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- TOC entry 6 (class 2615 OID 16600)
-- Name: aqua_nova; Type: SCHEMA; Schema: -; Owner: postgres
--

CREATE SCHEMA aqua_nova;


ALTER SCHEMA aqua_nova OWNER TO postgres;

--
-- TOC entry 896 (class 1247 OID 16602)
-- Name: cel; Type: DOMAIN; Schema: aqua_nova; Owner: postgres
--

CREATE DOMAIN aqua_nova.cel AS character varying(10)
	CONSTRAINT cel_check CHECK (((VALUE)::text ~ '^3[0-5][0-9]{8}$'::text));


ALTER DOMAIN aqua_nova.cel OWNER TO postgres;

--
-- TOC entry 900 (class 1247 OID 16605)
-- Name: correo; Type: DOMAIN; Schema: aqua_nova; Owner: postgres
--

CREATE DOMAIN aqua_nova.correo AS text
	CONSTRAINT correo_check CHECK ((VALUE ~* '^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$'::text));


ALTER DOMAIN aqua_nova.correo OWNER TO postgres;

--
-- TOC entry 262 (class 1255 OID 41717)
-- Name: create_factura_on_compra_insert(); Type: FUNCTION; Schema: aqua_nova; Owner: postgres
--

CREATE FUNCTION aqua_nova.create_factura_on_compra_insert() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    INSERT INTO aqua_nova.facturas (
        fac_tipo,
        fac_referencia_id,
        fac_fecha,
        fac_total,
        fac_cantidad,
        fac_proveedor_cliente,
        usu_id,
        fac_estado
    ) VALUES (
        'COMPRA',
        NEW.cpr_id,
        NEW.cpr_fecha,
        NEW.cpr_total,
        NEW.cpr_cantidad,
        (SELECT prov_nombre FROM aqua_nova.proveedores WHERE prov_id = NEW.prov_id),
        NEW.usu_id,
        'PENDIENTE'
    );
    RETURN NEW;
END;
$$;


ALTER FUNCTION aqua_nova.create_factura_on_compra_insert() OWNER TO postgres;

--
-- TOC entry 263 (class 1255 OID 41719)
-- Name: create_factura_on_venta_insert(); Type: FUNCTION; Schema: aqua_nova; Owner: postgres
--

CREATE FUNCTION aqua_nova.create_factura_on_venta_insert() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    INSERT INTO aqua_nova.facturas (
        fac_tipo,
        fac_referencia_id,
        fac_fecha,
        fac_total,
        fac_cantidad,
        fac_proveedor_cliente,
        usu_id,
        fac_estado
    ) VALUES (
        'VENTA',
        NEW.ven_id,
        NEW.ven_fecha,
        NEW.ven_total,
        NEW.ven_cantidad,
        COALESCE((SELECT CONCAT(cli_nombre, ' ', cli_apellido) FROM aqua_nova.clientes WHERE cli_id = NEW.cli_id), 'Cliente Contado'),
        NEW.usu_id,
        'PENDIENTE'
    );
    RETURN NEW;
END;
$$;


ALTER FUNCTION aqua_nova.create_factura_on_venta_insert() OWNER TO postgres;

--
-- TOC entry 250 (class 1255 OID 16981)
-- Name: log_usuario_borrado(); Type: FUNCTION; Schema: aqua_nova; Owner: postgres
--

CREATE FUNCTION aqua_nova.log_usuario_borrado() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    INSERT INTO aqua_nova.auditoria_usuarios (usu_id, usu_nombre, usu_email, usu_contrasena)
    VALUES (OLD.usu_id, OLD.usu_nombre, OLD.usu_email, OLD.usu_contrasena);
    RETURN OLD;
END;
$$;


ALTER FUNCTION aqua_nova.log_usuario_borrado() OWNER TO postgres;

--
-- TOC entry 249 (class 1255 OID 41664)
-- Name: sync_cliente_rol_on_insert(); Type: FUNCTION; Schema: aqua_nova; Owner: postgres
--

CREATE FUNCTION aqua_nova.sync_cliente_rol_on_insert() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    NEW.cli_rol := (SELECT usu_rol FROM aqua_nova.usuarios WHERE usu_id = NEW.usu_id);
    RETURN NEW;
END;
$$;


ALTER FUNCTION aqua_nova.sync_cliente_rol_on_insert() OWNER TO postgres;

--
-- TOC entry 251 (class 1255 OID 41666)
-- Name: sync_cliente_rol_on_update(); Type: FUNCTION; Schema: aqua_nova; Owner: postgres
--

CREATE FUNCTION aqua_nova.sync_cliente_rol_on_update() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF NEW.usu_id IS NOT NULL THEN
        NEW.cli_rol := (SELECT usu_rol FROM aqua_nova.usuarios WHERE usu_id = NEW.usu_id);
    END IF;
    RETURN NEW;
END;
$$;


ALTER FUNCTION aqua_nova.sync_cliente_rol_on_update() OWNER TO postgres;

--
-- TOC entry 254 (class 1255 OID 41672)
-- Name: sync_clientes_rol_on_usuario_update(); Type: FUNCTION; Schema: aqua_nova; Owner: postgres
--

CREATE FUNCTION aqua_nova.sync_clientes_rol_on_usuario_update() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF NEW.usu_rol != OLD.usu_rol THEN
        UPDATE aqua_nova.clientes
        SET cli_rol = NEW.usu_rol
        WHERE usu_id = NEW.usu_id;
    END IF;
    RETURN NEW;
END;
$$;


ALTER FUNCTION aqua_nova.sync_clientes_rol_on_usuario_update() OWNER TO postgres;

--
-- TOC entry 252 (class 1255 OID 41668)
-- Name: sync_empleado_rol_on_insert(); Type: FUNCTION; Schema: aqua_nova; Owner: postgres
--

CREATE FUNCTION aqua_nova.sync_empleado_rol_on_insert() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    NEW.emp_rol := (SELECT usu_rol FROM aqua_nova.usuarios WHERE usu_id = NEW.usu_id);
    RETURN NEW;
END;
$$;


ALTER FUNCTION aqua_nova.sync_empleado_rol_on_insert() OWNER TO postgres;

--
-- TOC entry 253 (class 1255 OID 41670)
-- Name: sync_empleado_rol_on_update(); Type: FUNCTION; Schema: aqua_nova; Owner: postgres
--

CREATE FUNCTION aqua_nova.sync_empleado_rol_on_update() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF NEW.usu_id IS NOT NULL THEN
        NEW.emp_rol := (SELECT usu_rol FROM aqua_nova.usuarios WHERE usu_id = NEW.usu_id);
    END IF;
    RETURN NEW;
END;
$$;


ALTER FUNCTION aqua_nova.sync_empleado_rol_on_update() OWNER TO postgres;

--
-- TOC entry 255 (class 1255 OID 41674)
-- Name: sync_empleados_rol_on_usuario_update(); Type: FUNCTION; Schema: aqua_nova; Owner: postgres
--

CREATE FUNCTION aqua_nova.sync_empleados_rol_on_usuario_update() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF NEW.usu_rol != OLD.usu_rol THEN
        UPDATE aqua_nova.empleados
        SET emp_rol = NEW.usu_rol
        WHERE usu_id = NEW.usu_id;
    END IF;
    RETURN NEW;
END;
$$;


ALTER FUNCTION aqua_nova.sync_empleados_rol_on_usuario_update() OWNER TO postgres;

--
-- TOC entry 258 (class 1255 OID 41680)
-- Name: update_stock_on_compra_delete(); Type: FUNCTION; Schema: aqua_nova; Owner: postgres
--

CREATE FUNCTION aqua_nova.update_stock_on_compra_delete() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    UPDATE aqua_nova.productos
    SET prod_stock = CAST(prod_stock AS INTEGER) - OLD.chp_cantidad
    WHERE prod_id = OLD.prod_id;
    RETURN OLD;
END;
$$;


ALTER FUNCTION aqua_nova.update_stock_on_compra_delete() OWNER TO postgres;

--
-- TOC entry 256 (class 1255 OID 41676)
-- Name: update_stock_on_compra_insert(); Type: FUNCTION; Schema: aqua_nova; Owner: postgres
--

CREATE FUNCTION aqua_nova.update_stock_on_compra_insert() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    UPDATE aqua_nova.productos
    SET prod_stock = CAST(prod_stock AS INTEGER) + NEW.chp_cantidad
    WHERE prod_id = NEW.prod_id;
    RETURN NEW;
END;
$$;


ALTER FUNCTION aqua_nova.update_stock_on_compra_insert() OWNER TO postgres;

--
-- TOC entry 257 (class 1255 OID 41678)
-- Name: update_stock_on_compra_update(); Type: FUNCTION; Schema: aqua_nova; Owner: postgres
--

CREATE FUNCTION aqua_nova.update_stock_on_compra_update() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF NEW.chp_cantidad != OLD.chp_cantidad THEN
        UPDATE aqua_nova.productos
        SET prod_stock = CAST(prod_stock AS INTEGER) - OLD.chp_cantidad + NEW.chp_cantidad
        WHERE prod_id = NEW.prod_id;
    END IF;
    RETURN NEW;
END;
$$;


ALTER FUNCTION aqua_nova.update_stock_on_compra_update() OWNER TO postgres;

--
-- TOC entry 261 (class 1255 OID 41686)
-- Name: update_stock_on_venta_delete(); Type: FUNCTION; Schema: aqua_nova; Owner: postgres
--

CREATE FUNCTION aqua_nova.update_stock_on_venta_delete() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    UPDATE aqua_nova.productos
    SET prod_stock = CAST(prod_stock AS INTEGER) + OLD.phv_cantidad
    WHERE prod_id = OLD.prod_id;
    RETURN OLD;
END;
$$;


ALTER FUNCTION aqua_nova.update_stock_on_venta_delete() OWNER TO postgres;

--
-- TOC entry 259 (class 1255 OID 41682)
-- Name: update_stock_on_venta_insert(); Type: FUNCTION; Schema: aqua_nova; Owner: postgres
--

CREATE FUNCTION aqua_nova.update_stock_on_venta_insert() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    UPDATE aqua_nova.productos
    SET prod_stock = CAST(prod_stock AS INTEGER) - NEW.phv_cantidad
    WHERE prod_id = NEW.prod_id;
    RETURN NEW;
END;
$$;


ALTER FUNCTION aqua_nova.update_stock_on_venta_insert() OWNER TO postgres;

--
-- TOC entry 260 (class 1255 OID 41684)
-- Name: update_stock_on_venta_update(); Type: FUNCTION; Schema: aqua_nova; Owner: postgres
--

CREATE FUNCTION aqua_nova.update_stock_on_venta_update() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF NEW.phv_cantidad != OLD.phv_cantidad THEN
        UPDATE aqua_nova.productos
        SET prod_stock = CAST(prod_stock AS INTEGER) + OLD.phv_cantidad - NEW.phv_cantidad
        WHERE prod_id = NEW.prod_id;
    END IF;
    RETURN NEW;
END;
$$;


ALTER FUNCTION aqua_nova.update_stock_on_venta_update() OWNER TO postgres;

--
-- TOC entry 248 (class 1255 OID 16979)
-- Name: log_usuario_borrado(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.log_usuario_borrado() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    INSERT INTO auditoria_usuarios (usu_id, usu_nombre, usu_email, usu_contrasena)
    VALUES (OLD.usu_id, OLD.usu_nombre, OLD.usu_email, OLD.usu_contrasena);
    RETURN OLD;
END;
$$;


ALTER FUNCTION public.log_usuario_borrado() OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 241 (class 1259 OID 16970)
-- Name: auditoria_usuarios; Type: TABLE; Schema: aqua_nova; Owner: postgres
--

CREATE TABLE aqua_nova.auditoria_usuarios (
    id integer NOT NULL,
    usu_id integer,
    usu_nombre character varying(45),
    usu_email text,
    usu_contrasena character varying(255),
    fecha_borrado timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE aqua_nova.auditoria_usuarios OWNER TO postgres;

--
-- TOC entry 240 (class 1259 OID 16969)
-- Name: auditoria_usuarios_id_seq; Type: SEQUENCE; Schema: aqua_nova; Owner: postgres
--

ALTER TABLE aqua_nova.auditoria_usuarios ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME aqua_nova.auditoria_usuarios_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 220 (class 1259 OID 16607)
-- Name: clientes; Type: TABLE; Schema: aqua_nova; Owner: postgres
--

CREATE TABLE aqua_nova.clientes (
    cli_id integer NOT NULL,
    cli_nombre character varying(70),
    cli_apellido character varying(70),
    cli_email aqua_nova.correo NOT NULL,
    cli_telefono aqua_nova.cel NOT NULL,
    cli_direccion character varying(100),
    usu_id integer,
    cli_rol character varying(45)
);


ALTER TABLE aqua_nova.clientes OWNER TO postgres;

--
-- TOC entry 5221 (class 0 OID 0)
-- Dependencies: 220
-- Name: COLUMN clientes.cli_rol; Type: COMMENT; Schema: aqua_nova; Owner: postgres
--

COMMENT ON COLUMN aqua_nova.clientes.cli_rol IS 'Rol heredado de usuarios.usu_rol (sincronizado vía TRIGGER)';


--
-- TOC entry 221 (class 1259 OID 16615)
-- Name: clientes_cli_id_seq; Type: SEQUENCE; Schema: aqua_nova; Owner: postgres
--

ALTER TABLE aqua_nova.clientes ALTER COLUMN cli_id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME aqua_nova.clientes_cli_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 245 (class 1259 OID 41626)
-- Name: compra_has_productos; Type: TABLE; Schema: aqua_nova; Owner: postgres
--

CREATE TABLE aqua_nova.compra_has_productos (
    chp_id integer NOT NULL,
    cpr_id integer NOT NULL,
    prod_id integer NOT NULL,
    chp_cantidad integer NOT NULL,
    chp_precio_unitario numeric(10,2) NOT NULL,
    chp_subtotal numeric(10,2) NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE aqua_nova.compra_has_productos OWNER TO postgres;

--
-- TOC entry 5222 (class 0 OID 0)
-- Dependencies: 245
-- Name: TABLE compra_has_productos; Type: COMMENT; Schema: aqua_nova; Owner: postgres
--

COMMENT ON TABLE aqua_nova.compra_has_productos IS 'Relación M:M entre compras y productos con detalle de cantidad y precio';


--
-- TOC entry 5223 (class 0 OID 0)
-- Dependencies: 245
-- Name: COLUMN compra_has_productos.chp_cantidad; Type: COMMENT; Schema: aqua_nova; Owner: postgres
--

COMMENT ON COLUMN aqua_nova.compra_has_productos.chp_cantidad IS 'Cantidad de este producto en esta compra';


--
-- TOC entry 5224 (class 0 OID 0)
-- Dependencies: 245
-- Name: COLUMN compra_has_productos.chp_precio_unitario; Type: COMMENT; Schema: aqua_nova; Owner: postgres
--

COMMENT ON COLUMN aqua_nova.compra_has_productos.chp_precio_unitario IS 'Precio unitario en el momento de la compra';


--
-- TOC entry 5225 (class 0 OID 0)
-- Dependencies: 245
-- Name: COLUMN compra_has_productos.chp_subtotal; Type: COMMENT; Schema: aqua_nova; Owner: postgres
--

COMMENT ON COLUMN aqua_nova.compra_has_productos.chp_subtotal IS 'chp_cantidad × chp_precio_unitario';


--
-- TOC entry 244 (class 1259 OID 41625)
-- Name: compra_has_productos_chp_id_seq; Type: SEQUENCE; Schema: aqua_nova; Owner: postgres
--

CREATE SEQUENCE aqua_nova.compra_has_productos_chp_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE aqua_nova.compra_has_productos_chp_id_seq OWNER TO postgres;

--
-- TOC entry 5226 (class 0 OID 0)
-- Dependencies: 244
-- Name: compra_has_productos_chp_id_seq; Type: SEQUENCE OWNED BY; Schema: aqua_nova; Owner: postgres
--

ALTER SEQUENCE aqua_nova.compra_has_productos_chp_id_seq OWNED BY aqua_nova.compra_has_productos.chp_id;


--
-- TOC entry 239 (class 1259 OID 16870)
-- Name: compras; Type: TABLE; Schema: aqua_nova; Owner: postgres
--

CREATE TABLE aqua_nova.compras (
    cpr_id integer NOT NULL,
    cpr_total numeric NOT NULL,
    cpr_cantidad integer NOT NULL,
    cpr_fecha date NOT NULL,
    usu_id integer NOT NULL,
    prov_id integer NOT NULL
);


ALTER TABLE aqua_nova.compras OWNER TO postgres;

--
-- TOC entry 5227 (class 0 OID 0)
-- Dependencies: 239
-- Name: COLUMN compras.prov_id; Type: COMMENT; Schema: aqua_nova; Owner: postgres
--

COMMENT ON COLUMN aqua_nova.compras.prov_id IS 'FK a proveedores - a qué proveedor le compramos';


--
-- TOC entry 238 (class 1259 OID 16869)
-- Name: compras_cpr_id_seq; Type: SEQUENCE; Schema: aqua_nova; Owner: postgres
--

CREATE SEQUENCE aqua_nova.compras_cpr_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE aqua_nova.compras_cpr_id_seq OWNER TO postgres;

--
-- TOC entry 5228 (class 0 OID 0)
-- Dependencies: 238
-- Name: compras_cpr_id_seq; Type: SEQUENCE OWNED BY; Schema: aqua_nova; Owner: postgres
--

ALTER SEQUENCE aqua_nova.compras_cpr_id_seq OWNED BY aqua_nova.compras.cpr_id;


--
-- TOC entry 222 (class 1259 OID 16628)
-- Name: costos; Type: TABLE; Schema: aqua_nova; Owner: postgres
--

CREATE TABLE aqua_nova.costos (
    cos_id integer NOT NULL,
    cos_descripcion character varying(45) NOT NULL,
    cos_monto numeric NOT NULL,
    cos_fecha date NOT NULL,
    cos_fuente character varying(45) NOT NULL,
    emp_id integer NOT NULL,
    usu_id integer NOT NULL
);


ALTER TABLE aqua_nova.costos OWNER TO postgres;

--
-- TOC entry 223 (class 1259 OID 16632)
-- Name: costos_cos_id_seq; Type: SEQUENCE; Schema: aqua_nova; Owner: postgres
--

ALTER TABLE aqua_nova.costos ALTER COLUMN cos_id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME aqua_nova.costos_cos_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 224 (class 1259 OID 16633)
-- Name: empleados; Type: TABLE; Schema: aqua_nova; Owner: postgres
--

CREATE TABLE aqua_nova.empleados (
    emp_id integer NOT NULL,
    emp_nombre character varying(70),
    emp_apellido character varying(70),
    emp_cargo character varying(45),
    emp_salario numeric(10,2),
    emp_fecha_contratacion date,
    usu_id integer,
    emp_rol character varying(45)
);


ALTER TABLE aqua_nova.empleados OWNER TO postgres;

--
-- TOC entry 5229 (class 0 OID 0)
-- Dependencies: 224
-- Name: COLUMN empleados.emp_rol; Type: COMMENT; Schema: aqua_nova; Owner: postgres
--

COMMENT ON COLUMN aqua_nova.empleados.emp_rol IS 'Rol heredado de usuarios.usu_rol (sincronizado vía TRIGGER)';


--
-- TOC entry 225 (class 1259 OID 16637)
-- Name: empleados_emp_id_seq; Type: SEQUENCE; Schema: aqua_nova; Owner: postgres
--

ALTER TABLE aqua_nova.empleados ALTER COLUMN emp_id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME aqua_nova.empleados_emp_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 247 (class 1259 OID 41689)
-- Name: facturas; Type: TABLE; Schema: aqua_nova; Owner: postgres
--

CREATE TABLE aqua_nova.facturas (
    fac_id integer NOT NULL,
    fac_tipo character varying(45) NOT NULL,
    fac_referencia_id integer NOT NULL,
    fac_fecha date NOT NULL,
    fac_total numeric(10,2) NOT NULL,
    fac_cantidad integer NOT NULL,
    fac_estado character varying(45) DEFAULT 'PENDIENTE'::character varying,
    fac_proveedor_cliente character varying(100),
    usu_id integer NOT NULL,
    fac_lote_id integer,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT facturas_fac_estado_check CHECK (((fac_estado)::text = ANY ((ARRAY['PENDIENTE'::character varying, 'PAGADA'::character varying, 'CANCELADA'::character varying])::text[]))),
    CONSTRAINT facturas_fac_tipo_check CHECK (((fac_tipo)::text = ANY ((ARRAY['COMPRA'::character varying, 'VENTA'::character varying])::text[])))
);


ALTER TABLE aqua_nova.facturas OWNER TO postgres;

--
-- TOC entry 5230 (class 0 OID 0)
-- Dependencies: 247
-- Name: TABLE facturas; Type: COMMENT; Schema: aqua_nova; Owner: postgres
--

COMMENT ON TABLE aqua_nova.facturas IS 'Tabla que agrupa compras y ventas para revisión y auditoría por lotes';


--
-- TOC entry 5231 (class 0 OID 0)
-- Dependencies: 247
-- Name: COLUMN facturas.fac_tipo; Type: COMMENT; Schema: aqua_nova; Owner: postgres
--

COMMENT ON COLUMN aqua_nova.facturas.fac_tipo IS 'Tipo de transacción: COMPRA o VENTA';


--
-- TOC entry 5232 (class 0 OID 0)
-- Dependencies: 247
-- Name: COLUMN facturas.fac_referencia_id; Type: COMMENT; Schema: aqua_nova; Owner: postgres
--

COMMENT ON COLUMN aqua_nova.facturas.fac_referencia_id IS 'ID de la compra o venta relacionada';


--
-- TOC entry 5233 (class 0 OID 0)
-- Dependencies: 247
-- Name: COLUMN facturas.fac_estado; Type: COMMENT; Schema: aqua_nova; Owner: postgres
--

COMMENT ON COLUMN aqua_nova.facturas.fac_estado IS 'Estado de pago: PENDIENTE, PAGADA, CANCELADA';


--
-- TOC entry 5234 (class 0 OID 0)
-- Dependencies: 247
-- Name: COLUMN facturas.fac_lote_id; Type: COMMENT; Schema: aqua_nova; Owner: postgres
--

COMMENT ON COLUMN aqua_nova.facturas.fac_lote_id IS 'Para agrupar múltiples facturas en un lote de auditoría';


--
-- TOC entry 246 (class 1259 OID 41688)
-- Name: facturas_fac_id_seq; Type: SEQUENCE; Schema: aqua_nova; Owner: postgres
--

CREATE SEQUENCE aqua_nova.facturas_fac_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE aqua_nova.facturas_fac_id_seq OWNER TO postgres;

--
-- TOC entry 5235 (class 0 OID 0)
-- Dependencies: 246
-- Name: facturas_fac_id_seq; Type: SEQUENCE OWNED BY; Schema: aqua_nova; Owner: postgres
--

ALTER SEQUENCE aqua_nova.facturas_fac_id_seq OWNED BY aqua_nova.facturas.fac_id;


--
-- TOC entry 226 (class 1259 OID 16638)
-- Name: gastos; Type: TABLE; Schema: aqua_nova; Owner: postgres
--

CREATE TABLE aqua_nova.gastos (
    gas_id integer NOT NULL,
    gas_descripcion character varying(45) NOT NULL,
    gas_monto numeric NOT NULL,
    gas_fecha date NOT NULL,
    emp_id integer NOT NULL,
    usu_id integer NOT NULL
);


ALTER TABLE aqua_nova.gastos OWNER TO postgres;

--
-- TOC entry 227 (class 1259 OID 16645)
-- Name: gastos_gas_id_seq; Type: SEQUENCE; Schema: aqua_nova; Owner: postgres
--

ALTER TABLE aqua_nova.gastos ALTER COLUMN gas_id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME aqua_nova.gastos_gas_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 228 (class 1259 OID 16646)
-- Name: ingresos; Type: TABLE; Schema: aqua_nova; Owner: postgres
--

CREATE TABLE aqua_nova.ingresos (
    ing_id integer NOT NULL,
    ing_descripcion character varying(45) NOT NULL,
    ing_monto numeric NOT NULL,
    ing_fecha date NOT NULL,
    ing_fuente character varying(45) NOT NULL,
    usu_id integer NOT NULL
);


ALTER TABLE aqua_nova.ingresos OWNER TO postgres;

--
-- TOC entry 229 (class 1259 OID 16650)
-- Name: ingresos_ing_id_seq; Type: SEQUENCE; Schema: aqua_nova; Owner: postgres
--

ALTER TABLE aqua_nova.ingresos ALTER COLUMN ing_id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME aqua_nova.ingresos_ing_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 230 (class 1259 OID 16651)
-- Name: productos; Type: TABLE; Schema: aqua_nova; Owner: postgres
--

CREATE TABLE aqua_nova.productos (
    prod_id integer NOT NULL,
    prod_nombre character varying(45) NOT NULL,
    prod_descripcion character varying(45) NOT NULL,
    prod_precio_venta numeric NOT NULL,
    prod_precio_compra numeric NOT NULL,
    prod_stock character varying(40) NOT NULL,
    prod_categoria character varying(45) NOT NULL,
    prov_id integer
);


ALTER TABLE aqua_nova.productos OWNER TO postgres;

--
-- TOC entry 5236 (class 0 OID 0)
-- Dependencies: 230
-- Name: COLUMN productos.prov_id; Type: COMMENT; Schema: aqua_nova; Owner: postgres
--

COMMENT ON COLUMN aqua_nova.productos.prov_id IS 'FK a proveedores - de qué proveedor es este producto';


--
-- TOC entry 231 (class 1259 OID 16655)
-- Name: productos_has_ventas; Type: TABLE; Schema: aqua_nova; Owner: postgres
--

CREATE TABLE aqua_nova.productos_has_ventas (
    phv_id integer NOT NULL,
    ven_id integer NOT NULL,
    prod_id integer NOT NULL,
    phv_cantidad integer,
    phv_precio_unitario numeric(10,2),
    phv_subtotal numeric(10,2),
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE aqua_nova.productos_has_ventas OWNER TO postgres;

--
-- TOC entry 5237 (class 0 OID 0)
-- Dependencies: 231
-- Name: TABLE productos_has_ventas; Type: COMMENT; Schema: aqua_nova; Owner: postgres
--

COMMENT ON TABLE aqua_nova.productos_has_ventas IS 'Relación M:M entre ventas y productos con detalle de cantidad y precio';


--
-- TOC entry 5238 (class 0 OID 0)
-- Dependencies: 231
-- Name: COLUMN productos_has_ventas.phv_cantidad; Type: COMMENT; Schema: aqua_nova; Owner: postgres
--

COMMENT ON COLUMN aqua_nova.productos_has_ventas.phv_cantidad IS 'Cantidad de este producto vendido en esta venta';


--
-- TOC entry 5239 (class 0 OID 0)
-- Dependencies: 231
-- Name: COLUMN productos_has_ventas.phv_precio_unitario; Type: COMMENT; Schema: aqua_nova; Owner: postgres
--

COMMENT ON COLUMN aqua_nova.productos_has_ventas.phv_precio_unitario IS 'Precio unitario en el momento de la venta';


--
-- TOC entry 5240 (class 0 OID 0)
-- Dependencies: 231
-- Name: COLUMN productos_has_ventas.phv_subtotal; Type: COMMENT; Schema: aqua_nova; Owner: postgres
--

COMMENT ON COLUMN aqua_nova.productos_has_ventas.phv_subtotal IS 'phv_cantidad × phv_precio_unitario';


--
-- TOC entry 232 (class 1259 OID 16661)
-- Name: productos_has_ventas_phv_id_seq; Type: SEQUENCE; Schema: aqua_nova; Owner: postgres
--

ALTER TABLE aqua_nova.productos_has_ventas ALTER COLUMN phv_id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME aqua_nova.productos_has_ventas_phv_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 233 (class 1259 OID 16662)
-- Name: productos_prod_id_seq; Type: SEQUENCE; Schema: aqua_nova; Owner: postgres
--

ALTER TABLE aqua_nova.productos ALTER COLUMN prod_id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME aqua_nova.productos_prod_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 243 (class 1259 OID 41595)
-- Name: proveedores; Type: TABLE; Schema: aqua_nova; Owner: postgres
--

CREATE TABLE aqua_nova.proveedores (
    prov_id integer NOT NULL,
    prov_nombre character varying(100) NOT NULL,
    prov_email aqua_nova.correo,
    prov_telefono aqua_nova.cel,
    prov_direccion character varying(100),
    prov_ciudad character varying(45),
    prov_pais character varying(45),
    prov_contacto character varying(70),
    prov_estado character varying(20) DEFAULT 'ACTIVO'::character varying,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE aqua_nova.proveedores OWNER TO postgres;

--
-- TOC entry 5241 (class 0 OID 0)
-- Dependencies: 243
-- Name: TABLE proveedores; Type: COMMENT; Schema: aqua_nova; Owner: postgres
--

COMMENT ON TABLE aqua_nova.proveedores IS 'Tabla de proveedores de productos';


--
-- TOC entry 5242 (class 0 OID 0)
-- Dependencies: 243
-- Name: COLUMN proveedores.prov_id; Type: COMMENT; Schema: aqua_nova; Owner: postgres
--

COMMENT ON COLUMN aqua_nova.proveedores.prov_id IS 'ID único del proveedor';


--
-- TOC entry 5243 (class 0 OID 0)
-- Dependencies: 243
-- Name: COLUMN proveedores.prov_nombre; Type: COMMENT; Schema: aqua_nova; Owner: postgres
--

COMMENT ON COLUMN aqua_nova.proveedores.prov_nombre IS 'Nombre del proveedor (único)';


--
-- TOC entry 5244 (class 0 OID 0)
-- Dependencies: 243
-- Name: COLUMN proveedores.prov_estado; Type: COMMENT; Schema: aqua_nova; Owner: postgres
--

COMMENT ON COLUMN aqua_nova.proveedores.prov_estado IS 'Estado del proveedor: ACTIVO o INACTIVO';


--
-- TOC entry 242 (class 1259 OID 41594)
-- Name: proveedores_prov_id_seq; Type: SEQUENCE; Schema: aqua_nova; Owner: postgres
--

CREATE SEQUENCE aqua_nova.proveedores_prov_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE aqua_nova.proveedores_prov_id_seq OWNER TO postgres;

--
-- TOC entry 5245 (class 0 OID 0)
-- Dependencies: 242
-- Name: proveedores_prov_id_seq; Type: SEQUENCE OWNED BY; Schema: aqua_nova; Owner: postgres
--

ALTER SEQUENCE aqua_nova.proveedores_prov_id_seq OWNED BY aqua_nova.proveedores.prov_id;


--
-- TOC entry 234 (class 1259 OID 16663)
-- Name: usuarios; Type: TABLE; Schema: aqua_nova; Owner: postgres
--

CREATE TABLE aqua_nova.usuarios (
    usu_id integer NOT NULL,
    usu_nombre character varying(45) NOT NULL,
    usu_email aqua_nova.correo NOT NULL,
    usu_contrasena character varying(100),
    usu_rol character varying(45) NOT NULL
);


ALTER TABLE aqua_nova.usuarios OWNER TO postgres;

--
-- TOC entry 235 (class 1259 OID 16670)
-- Name: usuarios_usu_id_seq; Type: SEQUENCE; Schema: aqua_nova; Owner: postgres
--

ALTER TABLE aqua_nova.usuarios ALTER COLUMN usu_id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME aqua_nova.usuarios_usu_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 236 (class 1259 OID 16671)
-- Name: ventas; Type: TABLE; Schema: aqua_nova; Owner: postgres
--

CREATE TABLE aqua_nova.ventas (
    ven_id integer NOT NULL,
    ven_total numeric(10,2) NOT NULL,
    ven_cantidad integer,
    ven_fecha date,
    usu_id integer,
    cli_id integer
);


ALTER TABLE aqua_nova.ventas OWNER TO postgres;

--
-- TOC entry 5246 (class 0 OID 0)
-- Dependencies: 236
-- Name: COLUMN ventas.cli_id; Type: COMMENT; Schema: aqua_nova; Owner: postgres
--

COMMENT ON COLUMN aqua_nova.ventas.cli_id IS 'FK a clientes - cliente al que se le vendió (NULL = venta al contado)';


--
-- TOC entry 237 (class 1259 OID 16676)
-- Name: ventas_ven_id_seq; Type: SEQUENCE; Schema: aqua_nova; Owner: postgres
--

ALTER TABLE aqua_nova.ventas ALTER COLUMN ven_id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME aqua_nova.ventas_ven_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 4953 (class 2604 OID 41629)
-- Name: compra_has_productos chp_id; Type: DEFAULT; Schema: aqua_nova; Owner: postgres
--

ALTER TABLE ONLY aqua_nova.compra_has_productos ALTER COLUMN chp_id SET DEFAULT nextval('aqua_nova.compra_has_productos_chp_id_seq'::regclass);


--
-- TOC entry 4947 (class 2604 OID 16873)
-- Name: compras cpr_id; Type: DEFAULT; Schema: aqua_nova; Owner: postgres
--

ALTER TABLE ONLY aqua_nova.compras ALTER COLUMN cpr_id SET DEFAULT nextval('aqua_nova.compras_cpr_id_seq'::regclass);


--
-- TOC entry 4955 (class 2604 OID 41692)
-- Name: facturas fac_id; Type: DEFAULT; Schema: aqua_nova; Owner: postgres
--

ALTER TABLE ONLY aqua_nova.facturas ALTER COLUMN fac_id SET DEFAULT nextval('aqua_nova.facturas_fac_id_seq'::regclass);


--
-- TOC entry 4949 (class 2604 OID 41598)
-- Name: proveedores prov_id; Type: DEFAULT; Schema: aqua_nova; Owner: postgres
--

ALTER TABLE ONLY aqua_nova.proveedores ALTER COLUMN prov_id SET DEFAULT nextval('aqua_nova.proveedores_prov_id_seq'::regclass);


--
-- TOC entry 5209 (class 0 OID 16970)
-- Dependencies: 241


-- Compatibilidad con el respaldo actualizado y TypeORM.
ALTER TABLE aqua_nova.usuarios
  ADD COLUMN IF NOT EXISTS usu_activo boolean NOT NULL DEFAULT true;

ALTER TABLE aqua_nova.productos
  ALTER COLUMN prod_nombre TYPE text,
  ALTER COLUMN prod_descripcion TYPE text,
  ALTER COLUMN prod_categoria TYPE text;

ALTER TABLE aqua_nova.productos
  ADD COLUMN IF NOT EXISTS prod_material text,
  ADD COLUMN IF NOT EXISTS prod_medidas text,
  ADD COLUMN IF NOT EXISTS prod_activo boolean NOT NULL DEFAULT true,
  ADD COLUMN IF NOT EXISTS prod_codigo character varying(100);

CREATE TABLE IF NOT EXISTS aqua_nova.migrations (
  id integer NOT NULL,
  "timestamp" bigint NOT NULL,
  name character varying(255) NOT NULL,
  CONSTRAINT migrations_pkey PRIMARY KEY (id),
  CONSTRAINT migrations_name_key UNIQUE (name)
);

CREATE SEQUENCE IF NOT EXISTS aqua_nova."ticketAgente_ticket_id_seq";
CREATE TABLE IF NOT EXISTS aqua_nova."ticketAgente" (
  ticket_id integer NOT NULL DEFAULT nextval('aqua_nova."ticketAgente_ticket_id_seq"'::regclass),
  "ticket_usuarioID" numeric NOT NULL,
  ticket_consulta character varying NOT NULL,
  "ticket_estadoConsulta" character varying NOT NULL,
  "ticket_estadoTicket" boolean NOT NULL,
  ticket_timestamp timestamp without time zone NOT NULL,
  CONSTRAINT "PK_ticketAgente" PRIMARY KEY (ticket_id)
);
ALTER SEQUENCE aqua_nova."ticketAgente_ticket_id_seq" OWNED BY aqua_nova."ticketAgente".ticket_id;



COPY aqua_nova.auditoria_usuarios (id, usu_id, usu_nombre, usu_email, usu_contrasena, fecha_borrado) FROM stdin;
16	34	cliente prueba	clientep@test.com	$2b$12$PmqNpirlk5jsKmXBuDrd0O4aTDk0elV6T/9o3JB2FS5kB8y6zqnD.	2026-11-28 13:47:22.738711
17	32	Cliente	correocliente@test.com	$2b$12$NhwsRz.0uh3ZMNfQSEo2b.1B5SAK2aQiDe1LLNcnnSUTGADrwL27a	2026-11-28 13:48:50.115828
\.

COPY aqua_nova.clientes (cli_id, cli_nombre, cli_apellido, cli_email, cli_telefono, cli_direccion, usu_id, cli_rol) FROM stdin;
\.

COPY aqua_nova.compra_has_productos (chp_id, cpr_id, prod_id, chp_cantidad, chp_precio_unitario, chp_subtotal, created_at) FROM stdin;
\.

COPY aqua_nova.compras (cpr_id, cpr_total, cpr_cantidad, cpr_fecha, usu_id, prov_id) FROM stdin;
\.

COPY aqua_nova.costos (cos_id, cos_descripcion, cos_monto, cos_fecha, cos_fuente, emp_id, usu_id) FROM stdin;
\.

COPY aqua_nova.empleados (emp_id, emp_nombre, emp_apellido, emp_cargo, emp_salario, emp_fecha_contratacion, usu_id, emp_rol) FROM stdin;
\.

COPY aqua_nova.facturas (fac_id, fac_tipo, fac_referencia_id, fac_fecha, fac_total, fac_cantidad, fac_estado, fac_proveedor_cliente, usu_id, fac_lote_id, created_at, updated_at) FROM stdin;
\.

COPY aqua_nova.gastos (gas_id, gas_descripcion, gas_monto, gas_fecha, emp_id, usu_id) FROM stdin;
\.

COPY aqua_nova.ingresos (ing_id, ing_descripcion, ing_monto, ing_fecha, ing_fuente, usu_id) FROM stdin;
\.

COPY aqua_nova.migrations (id, "timestamp", name) FROM stdin;
1	1795881660000	DropProductoReferencia1795881660000
2	1795890960000	AddUserLogicalDelete1795890960000
\.

COPY aqua_nova.productos (prod_id, prod_nombre, prod_descripcion, prod_precio_venta, prod_precio_compra, prod_stock, prod_categoria, prov_id, prod_material, prod_medidas, prod_activo, prod_codigo) FROM stdin;
1	Tubería PVC presión RDE 9 1/2"	Tubería PVC Presión RDE 9 Ø 1/2" (21 mm) tramo 6 m | Extremo liso para unión con cemento solvente SoldaMax PVC	24000	16500	975	Agua potable presión	3	PVC Rígido Tipo 1 Grado 1 | 500 PSI a 23°C	Diámetro nominal: 1/2"; Diámetro nominal (mm): 21.0; Diámetro exterior (mm): 21.34; Diámetro interior (mm): 16.6; Espesor pared (mm): 2.37	t	2900266
2	Tubería PVC presión RDE 11 3/4"	Tubería PVC Presión RDE 11 Ø 3/4" (26 mm) tramo 6 m | Extremo liso para unión con cemento solvente SoldaMax PVC	30000	20500	301	Agua potable presión	3	PVC Rígido Tipo 1 Grado 1 | 400 PSI a 23°C	Diámetro nominal: 3/4"; Diámetro nominal (mm): 26.0; Diámetro exterior (mm): 26.67; Diámetro interior (mm): 21.81; Espesor pared (mm): 2.43	t	2900210
3	Tubería PVC presión RDE 13.5 1/2"	Tubería PVC Presión RDE 13.5 Ø 1/2" (21 mm) tramo 6 m | Extremo liso para unión con cemento solvente SoldaMax PVC	24000	16500	626	Agua potable presión	1	PVC Rígido Tipo 1 Grado 1 | 315 PSI a 23°C	Diámetro nominal: 1/2"; Diámetro nominal (mm): 21.0; Diámetro exterior (mm): 21.34; Diámetro interior (mm): 18.18; Espesor pared (mm): 1.58	t	2902449
4	Tubería PVC presión RDE 13.5 1"	Tubería PVC Presión RDE 13.5 Ø 1" (33 mm) tramo 6 m | Extremo liso para unión con cemento solvente SoldaMax PVC	39000	26500	932	Agua potable presión	5	PVC Rígido Tipo 1 Grado 1 | 315 PSI a 23°C	Diámetro nominal: 1"; Diámetro nominal (mm): 33.0; Diámetro exterior (mm): 33.4; Diámetro interior (mm): 28.48; Espesor pared (mm): 2.46	t	2900213
5	Tubería PVC presión RDE 21 3/4"	Tubería PVC Presión RDE 21 Ø 3/4" (26 mm) tramo 6 m | Extremo liso para unión con cemento solvente SoldaMax PVC	30000	20500	563	Agua potable presión	4	PVC Rígido Tipo 1 Grado 1 | 200 PSI a 23°C	Diámetro nominal: 3/4"; Diámetro nominal (mm): 26.0; Diámetro exterior (mm): 26.7; Diámetro interior (mm): 23.63; Espesor pared (mm): 1.52	t	2900237
6	Tubería PVC presión RDE 21 1"	Tubería PVC Presión RDE 21 Ø 1" (33 mm) tramo 6 m | Extremo liso para unión con cemento solvente SoldaMax PVC	39000	26500	329	Agua potable presión	1	PVC Rígido Tipo 1 Grado 1 | 200 PSI a 23°C	Diámetro nominal: 1"; Diámetro nominal (mm): 33.0; Diámetro exterior (mm): 33.4; Diámetro interior (mm): 30.2; Espesor pared (mm): 1.6	t	2900220
7	Tubería PVC presión RDE 21 1.1/4"	Tubería PVC Presión RDE 21 Ø 1.1/4" (42 mm) tramo 6 m | Extremo liso para unión con cemento solvente SoldaMax PVC	52000	35500	635	Agua potable presión	3	PVC Rígido Tipo 1 Grado 1 | 200 PSI a 23°C	Diámetro nominal: 1.1/4"; Diámetro nominal (mm): 42.0; Diámetro exterior (mm): 42.2; Diámetro interior (mm): 38.14; Espesor pared (mm): 2.01	t	2900225
8	Tubería PVC presión RDE 21 1.1/2"	Tubería PVC Presión RDE 21 Ø 1.1/2" (48 mm) tramo 6 m | Extremo liso para unión con cemento solvente SoldaMax PVC	68000	46000	29	Agua potable presión	2	PVC Rígido Tipo 1 Grado 1 | 200 PSI a 23°C	Diámetro nominal: 1.1/2"; Diámetro nominal (mm): 48.0; Diámetro exterior (mm): 48.3; Diámetro interior (mm): 43.68; Espesor pared (mm): 2.29	t	2902450
9	Tubería PVC presión RDE 21 2"	Tubería PVC Presión RDE 21 Ø 2" (60 mm) tramo 6 m | Extremo liso para unión con cemento solvente SoldaMax PVC	95000	64500	520	Agua potable presión	4	PVC Rígido Tipo 1 Grado 1 | 200 PSI a 23°C	Diámetro nominal: 2"; Diámetro nominal (mm): 60.0; Diámetro exterior (mm): 60.3; Diámetro interior (mm): 54.58; Espesor pared (mm): 2.87	t	2902453
10	Tubería PVC presión RDE 21 2.1/2"	Tubería PVC Presión RDE 21 Ø 2.1/2" (73 mm) tramo 6 m | Extremo liso para unión con cemento solvente SoldaMax PVC	125000	85000	492	Agua potable presión	1	PVC Rígido Tipo 1 Grado 1 | 200 PSI a 23°C	Diámetro nominal: 2.1/2"; Diámetro nominal (mm): 73.0; Diámetro exterior (mm): 73; Diámetro interior (mm): 66.07; Espesor pared (mm): 3.48	t	2900230
11	Tubería PVC presión RDE 21 3"	Tubería PVC Presión RDE 21 Ø 3" (88 mm) tramo 6 m | Extremo liso para unión con cemento solvente SoldaMax PVC	175000	119000	814	Agua potable presión	4	PVC Rígido Tipo 1 Grado 1 | 200 PSI a 23°C	Diámetro nominal: 3"; Diámetro nominal (mm): 88.0; Diámetro exterior (mm): 88.9; Diámetro interior (mm): 80.42; Espesor pared (mm): 4.24	t	2900233
12	Tubería PVC presión RDE 21 4"	Tubería PVC Presión RDE 21 Ø 4" (114 mm) tramo 6 m | Extremo liso para unión con cemento solvente SoldaMax PVC	250000	170000	935	Agua potable presión	5	PVC Rígido Tipo 1 Grado 1 | 200 PSI a 23°C	Diámetro nominal: 4"; Diámetro nominal (mm): 114.0; Diámetro exterior (mm): 114.3; Diámetro interior (mm): 103.42; Espesor pared (mm): 5.44	t	2900240
13	Tubería PVC presión RDE 21 6"	Tubería PVC Presión RDE 21 Ø 6" (168 mm) tramo 6 m | Extremo liso para unión con cemento solvente SoldaMax PVC	390000	265000	557	Agua potable presión	4	PVC Rígido Tipo 1 Grado 1 | 200 PSI a 23°C	Diámetro nominal: 6"; Diámetro nominal (mm): 168.0; Diámetro exterior (mm): 168.3; Diámetro interior (mm): 152.22; Espesor pared (mm): 8.03	t	2904616
14	Tubería PVC presión RDE 26 2"	Tubería PVC Presión RDE 26 Ø 2" (60 mm) tramo 6 m | Extremo liso para unión con cemento solvente SoldaMax PVC	95000	64500	194	Agua potable presión	1	PVC Rígido Tipo 1 Grado 1 | 160 PSI a 23°C	Diámetro nominal: 2"; Diámetro nominal (mm): 60.0; Diámetro exterior (mm): 60.3; Diámetro interior (mm): 55.7; Espesor pared (mm): 2.31	t	2900246
15	Tubería PVC presión RDE 26 3"	Tubería PVC Presión RDE 26 Ø 3" (88 mm) tramo 6 m | Extremo liso para unión con cemento solvente SoldaMax PVC	175000	119000	503	Agua potable presión	2	PVC Rígido Tipo 1 Grado 1 | 160 PSI a 23°C	Diámetro nominal: 3"; Diámetro nominal (mm): 88.0; Diámetro exterior (mm): 88.9; Diámetro interior (mm): 82.04; Espesor pared (mm): 3.43	t	2900251
16	Registro de incorporación 1/2" DZR x PE 16 mm	Registro de incorporación 1/2" DZR x PE 16 mm | Línea Acueducto PAVCO WAVIN para acometidas domiciliarias	19500	14000	497	Acueducto domiciliario	1	Cuerpo Polímero / Rosca DZR / Tuerca Azul	Diámetro/conexión: 1/2" NPT x PE 16 mm	t	2911850
17	Registro de incorporación 1/2" DZR x PE 20 mm	Registro de incorporación 1/2" DZR x PE 20 mm | Línea Acueducto PAVCO WAVIN para acometidas domiciliarias	19500	14000	317	Acueducto domiciliario	2	Cuerpo Polímero / Rosca DZR / Tuerca Verde	Diámetro/conexión: 1/2" NPT x PE 20 mm	t	2911851
18	Registro de incorporación 1/2" DZR x PEALPE 16 mm	Registro de incorporación 1/2" DZR x PEALPE 16 mm | Línea Acueducto PAVCO WAVIN para acometidas domiciliarias	22500	16500	336	Acueducto domiciliario	1	Cuerpo Polímero / Rosca DZR	Diámetro/conexión: 1/2" NPT x PE-AL-PE 16 mm	t	2911852
19	Registro de incorporación 3/4" DZR x PE 3/4"	Registro de incorporación 3/4" DZR x PE 3/4" | Línea Acueducto PAVCO WAVIN para acometidas domiciliarias	35500	25500	178	Acueducto domiciliario	5	Cuerpo Polímero / Rosca DZR	Diámetro/conexión: 3/4" NPT x PE 3/4"	t	2911854
70	Unión canal Raingo	Unión canal Raingo | Ajuste manual con hidrosello	20000	13500	524	Aguas lluvias	2	PVC Rígido resistente a rayos UV	Dimensiones/capacidad: Perfil Raingo	t	2901581
20	Registro de incorporación 3/4" DZR x PE 25 mm	Registro de incorporación 3/4" DZR x PE 25 mm | Línea Acueducto PAVCO WAVIN para acometidas domiciliarias	35500	25500	971	Acueducto domiciliario	3	Cuerpo Polímero / Rosca DZR	Diámetro/conexión: 3/4" NPT x PE 25 mm	t	2911853
21	Registro de corte antifraude 1/2" DZR x Telescópico PA	Registro de corte antifraude 1/2" DZR x Telescópico PA | Línea Acueducto PAVCO WAVIN para acometidas domiciliarias	24500	17500	787	Acueducto domiciliario	1	Manija Verde Antifraude / Poliamida PA	Diámetro/conexión: 1/2" DZR x Telescópico PA	t	2911855
22	Registro de corte antifraude 1/2" DZR interior x PE 16 mm	Registro de corte antifraude 1/2" DZR interior x PE 16 mm | Línea Acueducto PAVCO WAVIN para acometidas domiciliarias	16500	12000	814	Acueducto domiciliario	5	Manija Verde Antifraude / Inserto DZR	Diámetro/conexión: 1/2" DZR Int. x PE 16 mm	t	2911856
23	Registro de corte antifraude 1/2" DZR interior x PE 20 mm	Registro de corte antifraude 1/2" DZR interior x PE 20 mm | Línea Acueducto PAVCO WAVIN para acometidas domiciliarias	16500	12000	172	Acueducto domiciliario	4	Manija Verde Antifraude / Inserto DZR	Diámetro/conexión: 1/2" DZR Int. x PE 20 mm	t	2911857
24	Registro de corte antifraude 1/2" DZR interior x PEALPE 16 mm	Registro de corte antifraude 1/2" DZR interior x PEALPE 16 mm | Línea Acueducto PAVCO WAVIN para acometidas domiciliarias	20500	14500	497	Acueducto domiciliario	3	Manija Verde Antifraude / Inserto DZR	Diámetro/conexión: 1/2" DZR Int. x PEALPE 16 mm	t	2911858
25	Registro de corte antifraude 1/2" x 1/2" DZR interior corto	Registro de corte antifraude 1/2" x 1/2" DZR interior corto | Línea Acueducto PAVCO WAVIN para acometidas domiciliarias	17000	12000	870	Acueducto domiciliario	2	Manija Verde Antifraude / Doble Rosca DZR	Diámetro/conexión: 1/2" x 1/2" DZR Int. (Corto)	t	2911859
26	Registro de corte antifraude 1/2" x 1/2" DZR interior largo	Registro de corte antifraude 1/2" x 1/2" DZR interior largo | Línea Acueducto PAVCO WAVIN para acometidas domiciliarias	19500	14500	457	Acueducto domiciliario	3	Manija Verde Antifraude / Doble Rosca DZR	Diámetro/conexión: 1/2" x 1/2" DZR Int. (Largo)	t	2911860
27	Registro de corte antifraude 3/4" DZR interior x PE 25 mm	Registro de corte antifraude 3/4" DZR interior x PE 25 mm | Línea Acueducto PAVCO WAVIN para acometidas domiciliarias	28000	20500	135	Acueducto domiciliario	1	Manija Verde Antifraude / Inserto DZR	Diámetro/conexión: 3/4" DZR Int. x PE 25 mm	t	2911861
28	Registro de corte antifraude H DZR 3/4" x PF 3/4" PVC	Registro de corte antifraude H DZR 3/4" x PF 3/4" PVC | Línea Acueducto PAVCO WAVIN para acometidas domiciliarias	28000	20500	290	Acueducto domiciliario	4	Manija Verde Antifraude / Transición PVC	Diámetro/conexión: 3/4" H DZR x PF 3/4" PVC	t	2911862
29	Juego conectores medidor 45 mm - Tuerca 3/4" y niple 1/2"	Juego conectores medidor 45 mm - Tuerca 3/4" y niple 1/2" | Línea Acueducto PAVCO WAVIN para acometidas domiciliarias	7500	5500	954	Acueducto domiciliario	2	Poliamida PA-66 Negro + Empaque	Diámetro/conexión: Tuerca 3/4" x Niple 1/2" (45mm)	t	2911870
30	Juego conectores medidor 58 mm - Tuerca 3/4" y niple 1/2"	Juego conectores medidor 58 mm - Tuerca 3/4" y niple 1/2" | Línea Acueducto PAVCO WAVIN para acometidas domiciliarias	7500	5500	204	Acueducto domiciliario	4	Poliamida PA-66 Negro + Empaque	Diámetro/conexión: Tuerca 3/4" x Niple 1/2" (58mm)	t	2911871
31	Juego conectores medidor 45 mm - Tuerca 3/4"x1/2" y 7/8"x1/2"	Juego conectores medidor 45 mm - Tuerca 3/4"x1/2" y 7/8"x1/2" | Línea Acueducto PAVCO WAVIN para acometidas domiciliarias	8500	6000	259	Acueducto domiciliario	1	Poliamida PA-66 Negro + Empaque	Diámetro/conexión: Tuerca 3/4" y 7/8" x Niple 1/2"	t	2911872
32	Check Anti-retorno antifraude 1/2" DZR hembra x 1/2" macho	Check Anti-retorno antifraude 1/2" DZR hembra x 1/2" macho | Línea Acueducto PAVCO WAVIN para acometidas domiciliarias	17000	12500	569	Acueducto domiciliario	4	Polímero + Inserto Latón DZR	Diámetro/conexión: 1/2" Hembra DZR x 1/2" Macho	t	2911873
33	Registro de control 1/2" DZR interior con salida x Telescópico PA	Registro de control 1/2" DZR interior con salida x Telescópico PA | Línea Acueducto PAVCO WAVIN para acometidas domiciliarias	24000	17000	559	Acueducto domiciliario	1	Manija Azul Control / Poliamida PA	Diámetro/conexión: 1/2" DZR Int. x Telescópico PA	t	2911863
34	Registro de control 1/2" DZR interior x PE 16 mm	Registro de control 1/2" DZR interior x PE 16 mm | Línea Acueducto PAVCO WAVIN para acometidas domiciliarias	14500	10500	480	Acueducto domiciliario	1	Manija Azul Control / Inserto DZR	Diámetro/conexión: 1/2" DZR Int. x PE 16 mm	t	2911864
35	Registro de control 1/2" DZR interior x PE 20 mm	Registro de control 1/2" DZR interior x PE 20 mm | Línea Acueducto PAVCO WAVIN para acometidas domiciliarias	14500	10500	573	Acueducto domiciliario	2	Manija Azul Control / Inserto DZR	Diámetro/conexión: 1/2" DZR Int. x PE 20 mm	t	2911865
36	Registro de control 1/2" DZR interior con salida auxiliar PA	Registro de control 1/2" DZR interior con salida auxiliar PA | Línea Acueducto PAVCO WAVIN para acometidas domiciliarias	21500	15500	344	Acueducto domiciliario	3	Manija Azul Control / Poliamida PA	Diámetro/conexión: 1/2" DZR Int. + Salida Aux. PA	t	2911866
37	Registro de control 1/2" x 1/2" DZR interior corto	Registro de control 1/2" x 1/2" DZR interior corto | Línea Acueducto PAVCO WAVIN para acometidas domiciliarias	13500	10000	353	Acueducto domiciliario	3	Manija Azul Control / Doble Rosca DZR	Diámetro/conexión: 1/2" x 1/2" DZR Int. (Corto)	t	2911867
38	Registro de control 1/2" x 1/2" DZR interior largo	Registro de control 1/2" x 1/2" DZR interior largo | Línea Acueducto PAVCO WAVIN para acometidas domiciliarias	15000	10500	273	Acueducto domiciliario	5	Manija Azul Control / Doble Rosca DZR	Diámetro/conexión: 1/2" x 1/2" DZR Int. (Largo)	t	2911868
39	Registro control 3/4" macho DZR x 3/4" hembra DZR	Registro control 3/4" macho DZR x 3/4" hembra DZR | Línea Acueducto PAVCO WAVIN para acometidas domiciliarias	32500	23500	280	Acueducto domiciliario	1	Manija Azul Control / Latón DZR	Diámetro/conexión: 3/4" Macho DZR x 3/4" Hembra DZR	t	2911869
40	Tanque Botella Tapa Rosca 300 Litros Azul	Tanque Botella Tapa Rosca 300 Litros Azul | Instalar sobre losa plana, firme y nivelada mayor a la base	285000	194000	690	Almacenamiento	2	Polietileno 100% (PE 100) con protección UV	Capacidad (L): 300.0; Altura total (mm): 780.0; Diámetro base (mm): 919.0; Diámetro tapa (mm): 544.0	t	2905685
41	Tanque Botella Tapa Rosca 600 Litros Azul	Tanque Botella Tapa Rosca 600 Litros Azul | Instalar sobre losa plana, firme y nivelada mayor a la base	420000	285500	734	Almacenamiento	5	Polietileno 100% (PE 100) con protección UV	Capacidad (L): 600.0; Altura total (mm): 1250.0; Diámetro base (mm): 919.0; Diámetro tapa (mm): 544.0	t	2903125
42	Tanque Botella Tapa Rosca 1.100 Litros Azul	Tanque Botella Tapa Rosca 1.100 Litros Azul | Instalar sobre losa plana, firme y nivelada mayor a la base	645000	438500	427	Almacenamiento	2	Polietileno 100% (PE 100) con protección UV	Capacidad (L): 1100.0; Altura total (mm): 1345.0; Diámetro base (mm): 1108.0; Diámetro tapa (mm): 544.0	t	2904575
43	Válvula flotador de 1/2" (accesorio adicional)	Válvula flotador de 1/2" (accesorio adicional) (Cant: 1 UN) | Control automático de nivel de llenado	25000	17000	774	Almacenamiento	3	PVC Presión / Polímero	Diámetro/especificación: 1/2"; Cantidad (unidades): 1.0	t	2903922
44	Válvula cheque 1"	Válvula cheque 1" (Cant: 1 UN) | Evita retorno de agua hacia el tanque en bypass	40000	27000	774	Almacenamiento	3	PVC Presión / Polímero	Diámetro/especificación: 1"; Cantidad (unidades): 1.0	t	990000001
45	Válvula H2OFF 1" Soldada PVC	Válvula H2OFF 1" Soldada PVC (Cant: 1 UN) | Cierre principal de salida al servicio	40000	27000	666	Almacenamiento	1	PVC Presión / Polímero	Diámetro/especificación: 1"; Cantidad (unidades): 1.0	t	2903494
46	Válvula H2OFF 3/4" Soldada PVC	Válvula H2OFF 3/4" Soldada PVC (Cant: 1 UN) | Válvula de desagüe y lavado del tanque	40000	27000	547	Almacenamiento	1	PVC Presión / Polímero	Diámetro/especificación: 3/4"; Cantidad (unidades): 1.0	t	2903492
47	Válvula H2OFF 1/2" Soldada PVC	Válvula H2OFF 1/2" Soldada PVC (Cant: 2 UN) | Control de entrada y línea de bypass directo	40000	27000	875	Almacenamiento	5	PVC Presión / Polímero	Diámetro/especificación: 1/2"; Cantidad (unidades): 2.0	t	2903490
48	Tee reducida 1" x 3/4"	Tee reducida 1" x 3/4" (Cant: 2 UN) | Derivación a ventilación (3/4") y desagüe (3/4")	25000	17000	577	Almacenamiento	3	PVC Presión / Polímero	Diámetro/especificación: 1" x 3/4"; Cantidad (unidades): 2.0	t	2901532
49	Tee reducida 1" x 1/2"	Tee reducida 1" x 1/2" (Cant: 1 UN) | Empalme de línea bypass 1/2" a salida 1"	25000	17000	939	Almacenamiento	1	PVC Presión / Polímero	Diámetro/especificación: 1" x 1/2"; Cantidad (unidades): 1.0	t	2901530
50	Adaptador macho 1" PVC	Adaptador macho 1" PVC (Cant: 4 UN) | Conexión roscada en salida, rebose y cheque	25000	17000	980	Almacenamiento	2	PVC Presión / Polímero	Diámetro/especificación: 1"; Cantidad (unidades): 4.0	t	2900762
51	Codo 90° 1" PVC Presión	Codo 90° 1" PVC Presión (Cant: 1 UN) | Descarga vertical de tubería de rebose 1"	25000	17000	88	Almacenamiento	3	PVC Presión / Polímero	Diámetro/especificación: 1"; Cantidad (unidades): 1.0	t	2901105
52	Unión universal 1" PVC	Unión universal 1" PVC (Cant: 1 UN) | Desmontaje rápido para mantenimiento	25000	17000	602	Almacenamiento	2	PVC Presión / Polímero	Diámetro/especificación: 1"; Cantidad (unidades): 1.0	t	2901572
53	Tee 1/2" PVC Presión	Tee 1/2" PVC Presión (Cant: 1 UN) | Derivación de entrada hacia tanque y bypass	25000	17000	919	Almacenamiento	2	PVC Presión / Polímero	Diámetro/especificación: 1/2"; Cantidad (unidades): 1.0	t	2901498
54	Adaptador macho 1/2" PVC	Adaptador macho 1/2" PVC (Cant: 1 UN) | Acoplamiento a entrada superior 1/2"	25000	17000	97	Almacenamiento	4	PVC Presión / Polímero	Diámetro/especificación: 1/2"; Cantidad (unidades): 1.0	t	2900779
55	Salida para tanque 1" (adaptador tanque)	Salida para tanque 1" (adaptador tanque) (Cant: 2 UN) | Brida hermética para salida inferior y rebose	25000	17000	777	Almacenamiento	5	PVC Presión / Polímero	Diámetro/especificación: 1"; Cantidad (unidades): 2.0	t	2901278
56	Entrada para tanque 1/2" (adaptador tanque)	Entrada para tanque 1/2" (adaptador tanque) (Cant: 1 UN) | Brida hermética para alimentación superior	25000	17000	590	Almacenamiento	2	PVC Presión / Polímero	Diámetro/especificación: 1/2"; Cantidad (unidades): 1.0	t	2901254
57	Canal Amazona tramo 3.0 m (Perfil Pecho de Paloma)	Canal Amazona tramo 3.0 m (Perfil Pecho de Paloma) | Residencial, comercial e industrial	20000	13500	981	Aguas lluvias	4	PVC Rígido resistente a rayos UV	Dimensiones/capacidad: 3.0 m | Cap: 90 m² cubierta/bajante	t	2900115
58	Unión canal Amazona	Unión canal Amazona | Requiere 2 hidrosellos + lubricante silicona	20000	13500	592	Aguas lluvias	3	PVC Rígido resistente a rayos UV	Dimensiones/capacidad: Ancho 220 mm x Alto 160 mm	t	2901582
59	Unión de canal a bajante Amazona	Unión de canal a bajante Amazona | Se atornilla al muro o soporte metálico	20000	13500	296	Aguas lluvias	1	PVC Rígido resistente a rayos UV	Dimensiones/capacidad: Salida cuadrada 100x100 mm	t	990000002
60	Soporte de canal Amazona (PVC)	Soporte de canal Amazona (PVC) | Fijación sobre muro o fachada	20000	13500	434	Aguas lluvias	5	PVC Rígido resistente a rayos UV	Dimensiones/capacidad: Espaciamiento máx. 0.75 m	t	2901323
61	Soporte metálico colgante Amazona	Soporte metálico colgante Amazona | Para aleros largos o muros irregulares	20000	13500	163	Aguas lluvias	3	PVC Rígido resistente a rayos UV	Dimensiones/capacidad: Para fijación a roblón de teja	t	2903305
62	Tapa exterior izquierda Amazona	Tapa exterior izquierda Amazona | Cierre terminal con hidrosello	20000	13500	401	Aguas lluvias	1	PVC Rígido resistente a rayos UV	Dimensiones/capacidad: Extremo izquierdo de canal	t	2901329
63	Tapa exterior derecha Amazona	Tapa exterior derecha Amazona | Cierre terminal con hidrosello	20000	13500	890	Aguas lluvias	3	PVC Rígido resistente a rayos UV	Dimensiones/capacidad: Extremo derecho de canal	t	2901330
64	Tapa interior izquierda Amazona	Tapa interior izquierda Amazona | Acople a unión o esquina en extremo	20000	13500	780	Aguas lluvias	3	PVC Rígido resistente a rayos UV	Dimensiones/capacidad: Para accesorios extremos	t	2901327
65	Tapa interior derecha Amazona	Tapa interior derecha Amazona | Acople a unión o esquina en extremo	20000	13500	274	Aguas lluvias	2	PVC Rígido resistente a rayos UV	Dimensiones/capacidad: Para accesorios extremos	t	2901328
66	Unión esquina exterior Amazona (90°)	Unión esquina exterior Amazona (90°) | Giro exterior en esquinas de cubierta	20000	13500	379	Aguas lluvias	3	PVC Rígido resistente a rayos UV	Dimensiones/capacidad: 220 mm x 169.4 mm	t	2901586
67	Unión esquina interior Amazona (90°)	Unión esquina interior Amazona (90°) | Giro interior en esquinas de cubierta	20000	13500	604	Aguas lluvias	4	PVC Rígido resistente a rayos UV	Dimensiones/capacidad: 220 mm x 176.35 mm	t	2901587
68	Hidrosello canal Amazona	Hidrosello canal Amazona | Impide fugas y permite dilatación térmica	20000	13500	512	Aguas lluvias	1	PVC Rígido resistente a rayos UV	Dimensiones/capacidad: Sello elastomérico	t	2000270
69	Canal Raingo tramo 3.0 m (Extremos lisos)	Canal Raingo tramo 3.0 m (Extremos lisos) | Uso residencial	20000	13500	954	Aguas lluvias	1	PVC Rígido resistente a rayos UV	Dimensiones/capacidad: 3.0 m | Cap: 30 m² cubierta/bajante	t	2900117
71	Unión canal a bajante Raingo	Unión canal a bajante Raingo | Conecta canal Raingo a bajante estándar	20000	13500	530	Aguas lluvias	4	PVC Rígido resistente a rayos UV	Dimensiones/capacidad: Salida rectangular	t	2901583
72	Soporte canal Raingo	Soporte canal Raingo | Fijación directa a muro	20000	13500	44	Aguas lluvias	2	PVC Rígido resistente a rayos UV	Dimensiones/capacidad: Espaciamiento máx. 0.75 m	t	2901324
73	Soporte metálico Raingo	Soporte metálico Raingo | Instalación colgante en teja	20000	13500	414	Aguas lluvias	4	PVC Rígido resistente a rayos UV	Dimensiones/capacidad: Para fijación en cubierta	t	990000003
74	Tapa exterior Raingo	Tapa exterior Raingo | Ambidiestra para extremos de canal	20000	13500	566	Aguas lluvias	5	PVC Rígido resistente a rayos UV	Dimensiones/capacidad: Extremo de canal	t	2901331
75	Tapa interior Raingo	Tapa interior Raingo | Cierra boca libre de unión o esquina	20000	13500	843	Aguas lluvias	4	PVC Rígido resistente a rayos UV	Dimensiones/capacidad: Para accesorio en extremo	t	2901332
76	Unión esquina interior o exterior Raingo	Unión esquina interior o exterior Raingo | Colocar soportes cercanos (no se atornilla)	20000	13500	518	Aguas lluvias	1	PVC Rígido resistente a rayos UV	Dimensiones/capacidad: Reversible 90°	t	2901585
77	Hidrosello canal Raingo	Hidrosello canal Raingo | Lubricar con silicona PAVCO WAVIN	20000	13500	815	Aguas lluvias	3	PVC Rígido resistente a rayos UV	Dimensiones/capacidad: Sello elastomérico	t	2000271
78	Lubricante de silicona (frasco 28 gr)	Lubricante de silicona (frasco 28 gr) | Obligatorio en todos los sellos de caucho	20000	13500	755	Aguas lluvias	2	PVC Rígido resistente a rayos UV	Dimensiones/capacidad: Rinde ~60 sellos	t	2902740
79	Tornillo inoxidable fijación	Tornillo inoxidable fijación | Fijación de soportes sin corrosión	20000	13500	42	Aguas lluvias	1	PVC Rígido resistente a rayos UV	Dimensiones/capacidad: Acero inoxidable	t	2903365
80	Tramo de Bajante Rainmax (3.0 m)	Tramo de Bajante Rainmax (3.0 m) | Exclusiva para Canal Amazona (4x capacidad Raingo)	20000	13500	229	Aguas lluvias	3	PVC Rígido resistente a rayos UV	Dimensiones/capacidad: Sección cuadrada 100 x 100 mm	t	990000004
81	Unión Canal Amazona / Bajante Rainmax	Unión Canal Amazona / Bajante Rainmax | Transición directa desde canal Amazona	20000	13500	169	Aguas lluvias	5	PVC Rígido resistente a rayos UV	Dimensiones/capacidad: 100 x 100 mm	t	2909596
82	Unión Bajante Rainmax	Unión Bajante Rainmax | Dejar 6 mm de holgura para expansión térmica	20000	13500	799	Aguas lluvias	2	PVC Rígido resistente a rayos UV	Dimensiones/capacidad: 100 x 100 mm	t	2909595
83	Codo 45° Bajante Rainmax	Codo 45° Bajante Rainmax | Para desvíos en instalaciones colgantes	20000	13500	882	Aguas lluvias	4	PVC Rígido resistente a rayos UV	Dimensiones/capacidad: 100 x 100 mm	t	2909592
84	Codo 90° Bajante Rainmax	Codo 90° Bajante Rainmax | Soldar con Soldadura Líquida PVC si se usa en desvío	20000	13500	161	Aguas lluvias	1	PVC Rígido resistente a rayos UV	Dimensiones/capacidad: 100 x 100 mm	t	2909593
85	Soporte Bajante Rainmax	Soporte Bajante Rainmax | Fijación vertical a muro con chazo y tornillo inox	20000	13500	206	Aguas lluvias	5	PVC Rígido resistente a rayos UV	Dimensiones/capacidad: Espaciamiento máx. 1.50 m	t	2909594
86	Adaptador Bajante Rainmax / Alcantarillado	Adaptador Bajante Rainmax / Alcantarillado | Conexión subterránea a red pluvial	20000	13500	64	Aguas lluvias	3	PVC Rígido resistente a rayos UV	Dimensiones/capacidad: 100x100 mm a tubería alcantarillado	t	2909591
87	Bajante Raingo tramo 3.0 m + Accesorios	Bajante Raingo tramo 3.0 m + Accesorios | Adaptadores a 3" Lluvias (2900672) y 4" Sanitaria (2900673)	20000	13500	669	Aguas lluvias	4	PVC Rígido resistente a rayos UV	Dimensiones/capacidad: Codos 45° (2901057), 90° (2901058), Soporte (2901322), Unión (2901580)	t	990000005
88	Sanitaria y Aguas Lluvias	Tubería Sanitaria y Aguas Lluvias | NTC 1087 / ASTM D2665 / Res. 0501	37500	25500	808	Sanitaria y aguas lluvias	1	Tubería Sanitaria y Aguas Lluvias Ø 1.1/2" tramo 6 m	Diámetro nominal: 1.1/2"; Diámetro exterior (mm): 48.26; Diámetro interior (mm): 42.68; Espesor pared (mm): 2.79	t	2900319
89	Sanitaria y Aguas Lluvias	Tubería Sanitaria y Aguas Lluvias | NTC 1087 / ASTM D2665 / Res. 0501	50000	34000	446	Sanitaria y aguas lluvias	5	Tubería Sanitaria y Aguas Lluvias Ø 2" tramo 6 m	Diámetro nominal: 2"; Diámetro exterior (mm): 60.32; Diámetro interior (mm): 54.48; Espesor pared (mm): 2.92	t	2902515
90	Sanitaria y Aguas Lluvias	Tubería Sanitaria y Aguas Lluvias | NTC 1087 / ASTM D2665 / Res. 0501	75000	51000	672	Sanitaria y aguas lluvias	1	Tubería Sanitaria y Aguas Lluvias Ø 3" tramo 6 m	Diámetro nominal: 3"; Diámetro exterior (mm): 82.56; Diámetro interior (mm): 76.2; Espesor pared (mm): 3.18	t	2902517
91	Sanitaria y Aguas Lluvias	Tubería Sanitaria y Aguas Lluvias | NTC 1087 / ASTM D2665 / Res. 0501	100000	68000	878	Sanitaria y aguas lluvias	3	Tubería Sanitaria y Aguas Lluvias Ø 4" tramo 6 m	Diámetro nominal: 4"; Diámetro exterior (mm): 114.3; Diámetro interior (mm): 107.7; Espesor pared (mm): 3.3	t	2900331
92	Sanitaria y Aguas Lluvias	Tubería Sanitaria y Aguas Lluvias | NTC 1087 / ASTM D2665 / Res. 0501	150000	102000	363	Sanitaria y aguas lluvias	3	Tubería Sanitaria y Aguas Lluvias Ø 6" tramo 6 m	Diámetro nominal: 6"; Diámetro exterior (mm): 168.28; Diámetro interior (mm): 160.04; Espesor pared (mm): 4.12	t	2900336
93	Ventilación y Aguas Lluvias	Tubería Ventilación y Aguas Lluvias | NTC 1087 / ASTM D2665 / Res. 0501	37500	25500	271	Sanitaria y aguas lluvias	4	Tubería Ventilación y Aguas Lluvias Ø 1.1/2" tramo 6 m	Diámetro nominal: 1.1/2"; Diámetro exterior (mm): 48.26; Diámetro interior (mm): 45.22; Espesor pared (mm): 1.52	t	2900338
94	Ventilación y Aguas Lluvias	Tubería Ventilación y Aguas Lluvias | NTC 1087 / ASTM D2665 / Res. 0501	50000	34000	89	Sanitaria y aguas lluvias	1	Tubería Ventilación y Aguas Lluvias Ø 2" tramo 6 m	Diámetro nominal: 2"; Diámetro exterior (mm): 60.32; Diámetro interior (mm): 56.76; Espesor pared (mm): 1.78	t	2900341
95	Ventilación y Aguas Lluvias	Tubería Ventilación y Aguas Lluvias | NTC 1087 / ASTM D2665 / Res. 0501	75000	51000	554	Sanitaria y aguas lluvias	5	Tubería Ventilación y Aguas Lluvias Ø 3" tramo 6 m	Diámetro nominal: 3"; Diámetro exterior (mm): 82.56; Diámetro interior (mm): 79; Espesor pared (mm): 1.78	t	2900344
96	Ventilación y Aguas Lluvias	Tubería Ventilación y Aguas Lluvias | NTC 1087 / ASTM D2665 / Res. 0501	100000	68000	748	Sanitaria y aguas lluvias	5	Tubería Ventilación y Aguas Lluvias Ø 4" tramo 6 m	Diámetro nominal: 4"; Diámetro exterior (mm): 114.3; Diámetro interior (mm): 110.08; Espesor pared (mm): 2.11	t	2900347
97	Sanitaria Novatec (Referencia 2900323)	Tubería Sanitaria Novatec | NTC 1087 / ASTM D2665 / Res. 0501	50000	34000	823	Sanitaria y aguas lluvias	5	Tubería Sanitaria Novatec Ø 2" y 3" tramo 6 m	Diámetro nominal: 2" y 3"; Diámetro exterior (mm): 60.32 / 82.56; Diámetro interior (mm): 54.48 / 76.20; Espesor pared (mm): 2.92 / 3.18	t	2900323
98	Sanitaria Novatec (Referencia 2900326)	Tubería Sanitaria Novatec | NTC 1087 / ASTM D2665 / Res. 0501	50000	34000	633	Sanitaria y aguas lluvias	3	Tubería Sanitaria Novatec Ø 2" y 3" tramo 6 m	Diámetro nominal: 2" y 3"; Diámetro exterior (mm): 60.32 / 82.56; Diámetro interior (mm): 54.48 / 76.20; Espesor pared (mm): 2.92 / 3.18	t	2900326
99	Sanitaria Novatec (Referencia 2900330)	Tubería Sanitaria Novatec | NTC 1087 / ASTM D2665 / Res. 0501	100000	68000	962	Sanitaria y aguas lluvias	1	Tubería Sanitaria Novatec Ø 4" y 6" tramo 6 m	Diámetro nominal: 4" y 6"; Diámetro exterior (mm): 114.30 / 168.28; Diámetro interior (mm): 107.70 / 160.04; Espesor pared (mm): 3.30 / 4.12	t	2900330
100	Sanitaria Novatec (Referencia 2900335)	Tubería Sanitaria Novatec | NTC 1087 / ASTM D2665 / Res. 0501	100000	68000	661	Sanitaria y aguas lluvias	5	Tubería Sanitaria Novatec Ø 4" y 6" tramo 6 m	Diámetro nominal: 4" y 6"; Diámetro exterior (mm): 114.30 / 168.28; Diámetro interior (mm): 107.70 / 160.04; Espesor pared (mm): 3.30 / 4.12	t	2900335
101	Sanitaria Grandes Diámetros	Tubería Sanitaria Grandes Diámetros | NTC 1087 / ASTM D2665 / Res. 0501	200000	136000	416	Sanitaria y aguas lluvias	4	Tubería Sanitaria Grandes Diámetros Ø 8" tramo 6 m	Diámetro nominal: 8"; Diámetro exterior (mm): 219.08; Diámetro interior (mm): 208.42; Espesor pared (mm): 5.33	t	2900420
102	Sanitaria Grandes Diámetros	Tubería Sanitaria Grandes Diámetros | NTC 1087 / ASTM D2665 / Res. 0501	250000	170000	367	Sanitaria y aguas lluvias	3	Tubería Sanitaria Grandes Diámetros Ø 10" tramo 6 m	Diámetro nominal: 10"; Diámetro exterior (mm): 273.05; Diámetro interior (mm): 259.73; Espesor pared (mm): 6.66	t	2900421
103	Rollo sin filtro	Tubería PVC Drenaje Corrugada Perforada Rollo sin filtro Ø 65 mm (2.1/2") | Profundidad mín. 1.0 m a corona	375000	255000	467	Drenaje subterráneo	1	PVC Corrugado Pared Estructural | Rigidez 20 PSI | Impacto 60 lb/ft	Diámetro nominal: 65 mm (2.1/2"); Longitud (m): 150; Perforación L x A (mm): 12.0 x 1.2; Presentación: Rollo sin filtro; Perforaciones/anillo; anillos/m: 3 x 142; Área de drenaje (cm²/m): 61.0	t	2900143
104	Rollo sin filtro	Tubería PVC Drenaje Corrugada Perforada Rollo sin filtro Ø 100 mm (4") | Profundidad mín. 1.0 m a corona	110000	75000	804	Drenaje subterráneo	2	PVC Corrugado Pared Estructural | Rigidez 20 PSI | Impacto 60 lb/ft	Diámetro nominal: 100 mm (4"); Longitud (m): 25, 50, 100; Perforación L x A (mm): 12.0 x 1.2; Presentación: Rollo sin filtro; Perforaciones/anillo; anillos/m: 3 x 122; Área de drenaje (cm²/m): 53.0	t	2900146
105	Rollo sin filtro	Tubería PVC Drenaje Corrugada Perforada Rollo sin filtro Ø 160 mm (6") | Profundidad mín. 1.0 m a corona	125000	85000	677	Drenaje subterráneo	1	PVC Corrugado Pared Estructural | Rigidez 20 PSI | Impacto 60 lb/ft	Diámetro nominal: 160 mm (6"); Longitud (m): 50; Perforación L x A (mm): 14.0 x 1.5; Presentación: Rollo sin filtro; Perforaciones/anillo; anillos/m: 6 x 59; Área de drenaje (cm²/m): 74.0	t	2900150
106	Rollo sin filtro	Tubería PVC Drenaje Corrugada Perforada Rollo sin filtro Ø 200 mm (8") | Profundidad mín. 1.0 m a corona	87500	59500	36	Drenaje subterráneo	2	PVC Corrugado Pared Estructural | Rigidez 20 PSI | Impacto 60 lb/ft	Diámetro nominal: 200 mm (8"); Longitud (m): 35; Perforación L x A (mm): 16.0 x 1.5; Presentación: Rollo sin filtro; Perforaciones/anillo; anillos/m: 6 x 49; Área de drenaje (cm²/m): 71.0	t	2900152
107	Rollo con filtro geotextil	Tubería PVC Drenaje Corrugada Perforada Rollo con filtro geotextil Ø 65 mm (2.1/2") | Profundidad mín. 1.0 m a corona	375000	255000	28	Drenaje subterráneo	1	PVC Corrugado Pared Estructural | Rigidez 20 PSI | Impacto 60 lb/ft	Diámetro nominal: 65 mm (2.1/2"); Longitud (m): 150; Perforación L x A (mm): 12.0 x 1.2; Presentación: Rollo con filtro geotextil; Perforaciones/anillo; anillos/m: 3 x 142; Área de drenaje (cm²/m): 61.0	t	2900144
108	Rollo con filtro geotextil	Tubería PVC Drenaje Corrugada Perforada Rollo con filtro geotextil Ø 100 mm (4") | Profundidad mín. 1.0 m a corona	250000	170000	363	Drenaje subterráneo	1	PVC Corrugado Pared Estructural | Rigidez 20 PSI | Impacto 60 lb/ft	Diámetro nominal: 100 mm (4"); Longitud (m): 100; Perforación L x A (mm): 12.0 x 1.2; Presentación: Rollo con filtro geotextil; Perforaciones/anillo; anillos/m: 3 x 122; Área de drenaje (cm²/m): 53.0	t	2900147
109	Rollo con filtro geotextil	Tubería PVC Drenaje Corrugada Perforada Rollo con filtro geotextil Ø 160 mm (6") | Profundidad mín. 1.0 m a corona	125000	85000	687	Drenaje subterráneo	5	PVC Corrugado Pared Estructural | Rigidez 20 PSI | Impacto 60 lb/ft	Diámetro nominal: 160 mm (6"); Longitud (m): 50; Perforación L x A (mm): 14.0 x 1.5; Presentación: Rollo con filtro geotextil; Perforaciones/anillo; anillos/m: 6 x 59; Área de drenaje (cm²/m): 74.0	t	2900151
110	Rollo con filtro geotextil	Tubería PVC Drenaje Corrugada Perforada Rollo con filtro geotextil Ø 200 mm (8") | Profundidad mín. 1.0 m a corona	87500	59500	585	Drenaje subterráneo	3	PVC Corrugado Pared Estructural | Rigidez 20 PSI | Impacto 60 lb/ft	Diámetro nominal: 200 mm (8"); Longitud (m): 35; Perforación L x A (mm): 16.0 x 1.5; Presentación: Rollo con filtro geotextil; Perforaciones/anillo; anillos/m: 6 x 49; Área de drenaje (cm²/m): 71.0	t	2900153
111	Tramo 5 m con unión (Obra civil)	Tubería PVC Drenaje Corrugada Perforada Tramo 5 m con unión (Obra civil) Ø 65 mm (2.1/2") | Profundidad mín. 1.0 m a corona	125000	85000	699	Drenaje subterráneo	3	PVC Corrugado Pared Estructural | Rigidez 20 PSI | Impacto 60 lb/ft	Diámetro nominal: 65 mm (2.1/2"); Longitud (m): 5; Perforación L x A (mm): 12.0 x 1.2; Presentación: Tramo 5 m con unión (Obra civil); Perforaciones/anillo; anillos/m: 3 x 142; Área de drenaje (cm²/m): 61.0	t	2900145
112	Tramo 5 m con unión (Obra civil)	Tubería PVC Drenaje Corrugada Perforada Tramo 5 m con unión (Obra civil) Ø 100 mm (4") | Profundidad mín. 1.0 m a corona	125000	85000	157	Drenaje subterráneo	4	PVC Corrugado Pared Estructural | Rigidez 20 PSI | Impacto 60 lb/ft	Diámetro nominal: 100 mm (4"); Longitud (m): 5; Perforación L x A (mm): 12.0 x 1.2; Presentación: Tramo 5 m con unión (Obra civil); Perforaciones/anillo; anillos/m: 3 x 122; Área de drenaje (cm²/m): 53.0	t	2900148
113	Tramo 5 m con unión (Obra civil)	Tubería PVC Drenaje Corrugada Perforada Tramo 5 m con unión (Obra civil) Ø 160 mm (6") | Profundidad mín. 1.0 m a corona	125000	85000	301	Drenaje subterráneo	1	PVC Corrugado Pared Estructural | Rigidez 20 PSI | Impacto 60 lb/ft	Diámetro nominal: 160 mm (6"); Longitud (m): 5; Perforación L x A (mm): 14.0 x 1.5; Presentación: Tramo 5 m con unión (Obra civil); Perforaciones/anillo; anillos/m: 6 x 59; Área de drenaje (cm²/m): 74.0	t	2900149
114	Tramo 5 m con unión (Obra civil)	Tubería PVC Drenaje Corrugada Perforada Tramo 5 m con unión (Obra civil) Ø 200 mm (8") | Profundidad mín. 1.0 m a corona	125000	85000	736	Drenaje subterráneo	2	PVC Corrugado Pared Estructural | Rigidez 20 PSI | Impacto 60 lb/ft	Diámetro nominal: 200 mm (8"); Longitud (m): 5; Perforación L x A (mm): 16.0 x 1.5; Presentación: Tramo 5 m con unión (Obra civil); Perforaciones/anillo; anillos/m: 6 x 49; Área de drenaje (cm²/m): 71.0	t	2900154
115	Unión Drenaje 2.1/2"	PVC Estructural Drenaje | Click mecánico (sin sello) | Empalme entre espigos corrugados	25000	17000	522	Drenaje subterráneo	2	Unión Drenaje 2.1/2" - 65 mm (2.1/2")	Diámetro nominal: 65 mm (2.1/2"); Longitud (mm): 100; Diámetro (mm): 65.4; Sistema de acople: Click mecánico (sin sello)	t	2902930
116	Unión Drenaje 4"	PVC Estructural Drenaje | Click mecánico (sin sello) | Empalme entre espigos corrugados	25000	17000	722	Drenaje subterráneo	2	Unión Drenaje 4" - 100 mm (4")	Diámetro nominal: 100 mm (4"); Longitud (mm): 100; Diámetro (mm): 100.5; Sistema de acople: Click mecánico (sin sello)	t	2902931
117	Unión Drenaje 6"	PVC Estructural Drenaje | Click mecánico (sin sello) | Empalme entre espigos corrugados	25000	17000	948	Drenaje subterráneo	4	Unión Drenaje 6" - 160 mm (6")	Diámetro nominal: 160 mm (6"); Longitud (mm): 175; Diámetro (mm): 160.5; Sistema de acople: Click mecánico (sin sello)	t	2902932
118	Unión Drenaje 8"	PVC Estructural Drenaje | Click mecánico (sin sello) | Empalme entre espigos corrugados	25000	17000	762	Drenaje subterráneo	2	Unión Drenaje 8" - 200 mm (8")	Diámetro nominal: 200 mm (8"); Longitud (mm): 220; Diámetro (mm): 200.5; Sistema de acople: Click mecánico (sin sello)	t	2902933
119	Codo 90° Drenaje	PVC Estructural Drenaje | Click mecánico | Cambio de dirección a 90°	25000	17000	679	Drenaje subterráneo	3	Codo 90° Drenaje - 65 mm (2.1/2")	Diámetro nominal: 65 mm (2.1/2"); Longitud (mm): 1000; Diámetro (mm): 65.4; Sistema de acople: Click mecánico	t	2901059
120	Silla Drenaje 8" x 4"	PVC Estructural Drenaje | Acople a colector | Derivación lateral de dren a colector	25000	17000	602	Drenaje subterráneo	2	Silla Drenaje 8" x 4" - 200 x 100 mm (8x4")	Diámetro nominal: 200 x 100 mm (8x4"); Longitud (mm): 260; Diámetro (mm): 100.5; Sistema de acople: Acople a colector	t	2902763
121	Silla Drenaje 6" x 4"	PVC Estructural Drenaje | Acople a colector | Derivación lateral de dren a colector	25000	17000	995	Drenaje subterráneo	2	Silla Drenaje 6" x 4" - 160 x 100 mm (6x4")	Diámetro nominal: 160 x 100 mm (6x4"); Longitud (mm): 200; Diámetro (mm): 100.5; Sistema de acople: Acople a colector	t	2902765
122	Silla Drenaje 6" x 2.1/2"	PVC Estructural Drenaje | Acople a colector | Derivación lateral de dren a colector	25000	17000	970	Drenaje subterráneo	5	Silla Drenaje 6" x 2.1/2" - 160 x 65 mm (6x2.1/2")	Diámetro nominal: 160 x 65 mm (6x2.1/2"); Longitud (mm): 200; Diámetro (mm): 65.4; Sistema de acople: Acople a colector	t	2902764
123	Silla Drenaje 4" x 2.1/2"	PVC Estructural Drenaje | Acople a colector | Derivación lateral de dren a colector	25000	17000	879	Drenaje subterráneo	4	Silla Drenaje 4" x 2.1/2" - 100 x 65 mm (4x2.1/2")	Diámetro nominal: 100 x 65 mm (4x2.1/2"); Longitud (mm): 150; Diámetro (mm): 65.4; Sistema de acople: Acople a colector	t	2902991
124	Salida Drenaje 2.1/2"	PVC Estructural Drenaje | Con rejilla terminal | Descarga final evitando ingreso fauna	25000	17000	790	Drenaje subterráneo	5	Salida Drenaje 2.1/2" - 65 mm (2.1/2")	Diámetro nominal: 65 mm (2.1/2"); Longitud (mm): 1000; Diámetro (mm): 65.4; Sistema de acople: Con rejilla terminal	t	2902759
125	Salida Drenaje 4"	PVC Estructural Drenaje | Con rejilla terminal | Descarga final evitando ingreso fauna	25000	17000	948	Drenaje subterráneo	3	Salida Drenaje 4" - 100 mm (4")	Diámetro nominal: 100 mm (4"); Longitud (mm): 1000; Diámetro (mm): 100.5; Sistema de acople: Con rejilla terminal	t	2902760
126	Salida Drenaje 6" y 8"	PVC Estructural Drenaje | Con rejilla terminal | Descarga final evitando ingreso fauna	25000	17000	265	Drenaje subterráneo	4	Salida Drenaje 6" y 8" - 160 y 200 mm (6" y 8")	Diámetro nominal: 160 y 200 mm (6" y 8"); Longitud (mm): 1000; Diámetro (mm): 160.5 / 200.5; Sistema de acople: Con rejilla terminal	t	990000006
127	Tapón Drenaje 2.1/2" y 4"	PVC Estructural Drenaje | Click mecánico | Cierre de extremo aguas arriba	25000	17000	256	Drenaje subterráneo	4	Tapón Drenaje 2.1/2" y 4" - 65 y 100 mm	Diámetro nominal: 65 y 100 mm; Longitud (mm): 28; Diámetro (mm): 59.0 / 91.5; Sistema de acople: Click mecánico	t	990000007
128	Tapón Drenaje 6" y 8"	PVC Estructural Drenaje | Click mecánico | Cierre de extremo aguas arriba	25000	17000	783	Drenaje subterráneo	5	Tapón Drenaje 6" y 8" - 160 y 200 mm	Diámetro nominal: 160 y 200 mm; Longitud (mm): 28; Diámetro (mm): 145.5 / 184.5; Sistema de acople: Click mecánico	t	990000008
129	Reducción Concéntrica	PVC Estructural Drenaje | Click mecánico | Transición centrada de diámetro	25000	17000	634	Drenaje subterráneo	4	Reducción Concéntrica - 4x2.1/2" y 6x4"	Diámetro nominal: 4x2.1/2" y 6x4"; Longitud (mm): 121 / 240; Diámetro (mm): 65.4 / 100.1; Sistema de acople: Click mecánico	t	990000009
130	Reducción Excéntrica 8"x6"	PVC Estructural Drenaje | Click mecánico | Mantiene rasante inferior continua	25000	17000	975	Drenaje subterráneo	3	Reducción Excéntrica 8"x6" - 200 x 160 mm (8x6")	Diámetro nominal: 200 x 160 mm (8x6"); Longitud (mm): 240; Diámetro (mm): 200.5; Sistema de acople: Click mecánico	t	2902758
131	Uniones PVC Presión 1/2"	Uniones PVC Presión | Empalme recto de tubería | Unión: Campana soldada | Presión nominal varía según diámetro	15000	10000	961	Agua potable presión	3	NTC 1339 SCH 40	Diámetro/conexión: 1/2"	t	2901635
132	Uniones PVC Presión 3/4"	Uniones PVC Presión | Empalme recto de tubería | Unión: Campana soldada | Presión nominal varía según diámetro	15000	10000	761	Agua potable presión	5	NTC 1339 SCH 40	Diámetro/conexión: 3/4"	t	2901661
133	Uniones PVC Presión 1"	Uniones PVC Presión | Empalme recto de tubería | Unión: Campana soldada | Presión nominal varía según diámetro	15000	10000	369	Agua potable presión	4	NTC 1339 SCH 40	Diámetro/conexión: 1"	t	2901616
134	Uniones PVC Presión 2"	Uniones PVC Presión | Empalme recto de tubería | Unión: Campana soldada | Presión nominal varía según diámetro	15000	10000	224	Agua potable presión	3	NTC 1339 SCH 40	Diámetro/conexión: 2"	t	2901642
135	Uniones PVC Presión 4"	Uniones PVC Presión | Empalme recto de tubería | Unión: Campana soldada | Presión nominal varía según diámetro	15000	10000	219	Agua potable presión	4	NTC 1339 SCH 40	Diámetro/conexión: 4"	t	2901667
136	Codos 90° PVC Presión 1/2"	Codos 90° PVC Presión | Cambio de dirección 90° | Unión: Campana soldada | Soportar individualmente en red	15000	10000	155	Agua potable presión	5	NTC 1339 SCH 40	Diámetro/conexión: 1/2"	t	2901122
137	Codos 90° PVC Presión 3/4"	Codos 90° PVC Presión | Cambio de dirección 90° | Unión: Campana soldada | Soportar individualmente en red	15000	10000	602	Agua potable presión	3	NTC 1339 SCH 40	Diámetro/conexión: 3/4"	t	2901144
138	Codos 90° PVC Presión 2"	Codos 90° PVC Presión | Cambio de dirección 90° | Unión: Campana soldada | Soportar individualmente en red	15000	10000	520	Agua potable presión	1	NTC 1339 SCH 40	Diámetro/conexión: 2"	t	2901127
139	Codos 90° PVC Presión 4"	Codos 90° PVC Presión | Cambio de dirección 90° | Unión: Campana soldada | Soportar individualmente en red	15000	10000	671	Agua potable presión	1	NTC 1339 SCH 40	Diámetro/conexión: 4"	t	2901149
140	Codos 45° PVC Presión 1/2"	Codos 45° PVC Presión | Cambio de dirección 45° | Unión: Campana soldada | Menor pérdida de carga que 90°	15000	10000	127	Agua potable presión	3	NTC 1339 SCH 40	Diámetro/conexión: 1/2"	t	2901074
141	Codos 45° PVC Presión 3/4"	Codos 45° PVC Presión | Cambio de dirección 45° | Unión: Campana soldada | Menor pérdida de carga que 90°	15000	10000	781	Agua potable presión	3	NTC 1339 SCH 40	Diámetro/conexión: 3/4"	t	2901096
142	Codos 45° PVC Presión 1"	Codos 45° PVC Presión | Cambio de dirección 45° | Unión: Campana soldada | Menor pérdida de carga que 90°	15000	10000	158	Agua potable presión	3	NTC 1339 SCH 40	Diámetro/conexión: 1"	t	2901064
143	Codos 45° PVC Presión 2"	Codos 45° PVC Presión | Cambio de dirección 45° | Unión: Campana soldada | Menor pérdida de carga que 90°	15000	10000	464	Agua potable presión	2	NTC 1339 SCH 40	Diámetro/conexión: 2"	t	2901083
144	Codos 45° PVC Presión 4"	Codos 45° PVC Presión | Cambio de dirección 45° | Unión: Campana soldada | Menor pérdida de carga que 90°	15000	10000	112	Agua potable presión	2	NTC 1339 SCH 40	Diámetro/conexión: 4"	t	2901100
145	Tees y Tees Reducidas 3/4"	Tees y Tees Reducidas | Derivación en T a 90° | Unión: Campana soldada | Tees reducidas en 3/4x1/2, 1x1/2, 1x3/4	15000	10000	880	Agua potable presión	2	NTC 1339 SCH 40	Diámetro/conexión: 3/4"	t	2901519
146	Tees y Tees Reducidas 1"	Tees y Tees Reducidas | Derivación en T a 90° | Unión: Campana soldada | Tees reducidas en 3/4x1/2, 1x1/2, 1x3/4	15000	10000	885	Agua potable presión	4	NTC 1339 SCH 40	Diámetro/conexión: 1"	t	2901481
147	Tees y Tees Reducidas 3/4x1/2"	Tees y Tees Reducidas | Derivación en T a 90° | Unión: Campana soldada | Tees reducidas en 3/4x1/2, 1x1/2, 1x3/4	15000	10000	169	Agua potable presión	2	NTC 1339 SCH 40	Diámetro/conexión: 3/4x1/2"	t	2901538
148	Adaptadores Macho y Hembra 4"	Adaptadores Macho y Hembra | Transición PVC a rosca metálica | Unión: Soldado x Roscado | No roscar directamente el tubo PVC	15000	10000	725	Agua potable presión	4	NTC 1339 SCH 40	Diámetro/conexión: 4"	t	2900807
149	Adaptadores Macho y Hembra 1/2"	Adaptadores Macho y Hembra | Transición PVC a rosca metálica | Unión: Soldado x Roscado | No roscar directamente el tubo PVC	15000	10000	267	Agua potable presión	3	NTC 1339 SCH 40	Diámetro/conexión: 1/2"	t	2900714
150	Adaptadores Macho y Hembra 4"	Adaptadores Macho y Hembra | Transición PVC a rosca metálica | Unión: Soldado x Roscado | No roscar directamente el tubo PVC	15000	10000	916	Agua potable presión	2	NTC 1339 SCH 40	Diámetro/conexión: 4"	t	2900749
151	Tapones Soldados y Roscados 1/2"	Tapones Soldados y Roscados | Cierre terminal de línea | Unión: Campana o Rosca | Anclar extremos en pruebas hidrostáticas	15000	10000	219	Agua potable presión	3	NTC 1339 SCH 40	Diámetro/conexión: 1/2"	t	2901390
152	Tapones Soldados y Roscados 4"	Tapones Soldados y Roscados | Cierre terminal de línea | Unión: Campana o Rosca | Anclar extremos en pruebas hidrostáticas	15000	10000	992	Agua potable presión	2	NTC 1339 SCH 40	Diámetro/conexión: 4"	t	2901435
153	Tapones Soldados y Roscados 1/2"	Tapones Soldados y Roscados | Cierre terminal de línea | Unión: Campana o Rosca | Anclar extremos en pruebas hidrostáticas	15000	10000	178	Agua potable presión	4	NTC 1339 SCH 40	Diámetro/conexión: 1/2"	t	2901388
154	Tapones Soldados y Roscados 4"	Tapones Soldados y Roscados | Cierre terminal de línea | Unión: Campana o Rosca | Anclar extremos en pruebas hidrostáticas	15000	10000	13	Agua potable presión	1	NTC 1339 SCH 40	Diámetro/conexión: 4"	t	2901434
155	Bujes Soldados / Roscados 3/4x1/2"	Bujes Soldados / Roscados | Reducción de diámetro en campana | Unión: Espigo x Campana/Rosca | Amplia combinación de reducciones	15000	10000	960	Agua potable presión	5	NTC 1339 SCH 40	Diámetro/conexión: 3/4x1/2"	t	2900995
156	Bujes Soldados / Roscados 4x3"	Bujes Soldados / Roscados | Reducción de diámetro en campana | Unión: Espigo x Campana/Rosca | Amplia combinación de reducciones	15000	10000	764	Agua potable presión	5	NTC 1339 SCH 40	Diámetro/conexión: 4x3"	t	2901014
157	Unión Reparación Deslizante 1/2"	Unión Reparación Deslizante | Reparación en líneas fijas | Unión: Deslizante con sello | Permite reparar tramos sin juego axial	15000	10000	565	Agua potable presión	3	Clase 200 PSI	Diámetro/conexión: 1/2"	t	2903399
158	Unión Reparación Deslizante 3/4"	Unión Reparación Deslizante | Reparación en líneas fijas | Unión: Deslizante con sello | Permite reparar tramos sin juego axial	15000	10000	502	Agua potable presión	2	Clase 200 PSI	Diámetro/conexión: 3/4"	t	2903401
159	Unión Reparación Deslizante 1"	Unión Reparación Deslizante | Reparación en líneas fijas | Unión: Deslizante con sello | Permite reparar tramos sin juego axial	15000	10000	348	Agua potable presión	1	Clase 200 PSI	Diámetro/conexión: 1"	t	2903397
160	Unión Reparación Deslizante 1.1/2"	Unión Reparación Deslizante | Reparación en líneas fijas | Unión: Deslizante con sello | Permite reparar tramos sin juego axial	15000	10000	426	Agua potable presión	5	Clase 200 PSI	Diámetro/conexión: 1.1/2"	t	2903398
161	Unión Reparación Deslizante 2"	Unión Reparación Deslizante | Reparación en líneas fijas | Unión: Deslizante con sello | Permite reparar tramos sin juego axial	15000	10000	844	Agua potable presión	3	Clase 200 PSI	Diámetro/conexión: 2"	t	2903400
162	Brida Ajustable PVC SCH 80 3", 4 orif, 0.73kg	Brida Ajustable PVC SCH 80 | Transición bridada a otros materiales | Unión: Soldable + Tornillos | Anillo giratorio facilita alineación	15000	10000	906	Agua potable presión	4	Schedule 80	Diámetro/conexión: 3", 4 orif, 0.73kg	t	2903783
163	Brida Ajustable PVC SCH 80 4", 8 orif, 1.14kg	Brida Ajustable PVC SCH 80 | Transición bridada a otros materiales | Unión: Soldable + Tornillos | Anillo giratorio facilita alineación	15000	10000	186	Agua potable presión	5	Schedule 80	Diámetro/conexión: 4", 8 orif, 1.14kg	t	2903784
164	Brida Ajustable PVC SCH 80 6", 8 orif, 1.76kg	Brida Ajustable PVC SCH 80 | Transición bridada a otros materiales | Unión: Soldable + Tornillos | Anillo giratorio facilita alineación	15000	10000	848	Agua potable presión	5	Schedule 80	Diámetro/conexión: 6", 8 orif, 1.76kg	t	2903785
165	SoldaMax PVC (Cemento Solvente) 1/128	SoldaMax PVC (Cemento Solvente) | Unión química homogénea PVC | Unión: Aplicación con brocha | Rendimiento 1/4 Gal: 760 uniones 1/2", 45 de 4"	15000	10000	329	Agua potable presión	4	NTC 576	Diámetro/conexión: 1/128	t	2909997
166	SoldaMax PVC (Cemento Solvente) 1/64	SoldaMax PVC (Cemento Solvente) | Unión química homogénea PVC | Unión: Aplicación con brocha | Rendimiento 1/4 Gal: 760 uniones 1/2", 45 de 4"	15000	10000	143	Agua potable presión	2	NTC 576	Diámetro/conexión: 1/64	t	2909999
167	SoldaMax PVC (Cemento Solvente) 1/32	SoldaMax PVC (Cemento Solvente) | Unión química homogénea PVC | Unión: Aplicación con brocha | Rendimiento 1/4 Gal: 760 uniones 1/2", 45 de 4"	15000	10000	382	Agua potable presión	2	NTC 576	Diámetro/conexión: 1/32	t	2909998
168	SoldaMax PVC (Cemento Solvente) 1/16	SoldaMax PVC (Cemento Solvente) | Unión química homogénea PVC | Unión: Aplicación con brocha | Rendimiento 1/4 Gal: 760 uniones 1/2", 45 de 4"	15000	10000	525	Agua potable presión	2	NTC 576	Diámetro/conexión: 1/16	t	2910002
169	SoldaMax PVC (Cemento Solvente) 1/8	SoldaMax PVC (Cemento Solvente) | Unión química homogénea PVC | Unión: Aplicación con brocha | Rendimiento 1/4 Gal: 760 uniones 1/2", 45 de 4"	15000	10000	93	Agua potable presión	1	NTC 576	Diámetro/conexión: 1/8	t	2910001
170	SoldaMax PVC (Cemento Solvente) 1/4	SoldaMax PVC (Cemento Solvente) | Unión química homogénea PVC | Unión: Aplicación con brocha | Rendimiento 1/4 Gal: 760 uniones 1/2", 45 de 4"	15000	10000	143	Agua potable presión	2	NTC 576	Diámetro/conexión: 1/4	t	2910000
171	LimpiaMax (Limpiador Removedor) 28g	LimpiaMax (Limpiador Removedor) | Limpieza y preparación de PVC/CPVC | Unión: Trapo limpio humedecido | No diluir la soldadura con limpiador	15000	10000	687	Agua potable presión	3	Complemento NTC 576	Diámetro/conexión: 28g	t	2902735
172	LimpiaMax (Limpiador Removedor) 56g	LimpiaMax (Limpiador Removedor) | Limpieza y preparación de PVC/CPVC | Unión: Trapo limpio humedecido | No diluir la soldadura con limpiador	15000	10000	31	Agua potable presión	1	Complemento NTC 576	Diámetro/conexión: 56g	t	2902738
173	LimpiaMax (Limpiador Removedor) 112g	LimpiaMax (Limpiador Removedor) | Limpieza y preparación de PVC/CPVC | Unión: Trapo limpio humedecido | No diluir la soldadura con limpiador	15000	10000	644	Agua potable presión	2	Complemento NTC 576	Diámetro/conexión: 112g	t	2902736
174	LimpiaMax (Limpiador Removedor) 300g	LimpiaMax (Limpiador Removedor) | Limpieza y preparación de PVC/CPVC | Unión: Trapo limpio humedecido | No diluir la soldadura con limpiador	15000	10000	441	Agua potable presión	2	Complemento NTC 576	Diámetro/conexión: 300g	t	2902739
175	LimpiaMax (Limpiador Removedor) 760g	LimpiaMax (Limpiador Removedor) | Limpieza y preparación de PVC/CPVC | Unión: Trapo limpio humedecido | No diluir la soldadura con limpiador	15000	10000	741	Agua potable presión	4	Complemento NTC 576	Diámetro/conexión: 760g	t	2902737
176	Uniones Sanitarias 1.1/2"	Accesorios Sanitarios NTC 1341 | Uniones Sanitarias (Campana x Campana) | NTC 1341 / NTC 1500	15000	10000	961	Sanitaria y aguas lluvias	5	Campana x Campana	Diámetro/conexión: 1.1/2"	t	2901690
177	Uniones Sanitarias 2"	Accesorios Sanitarios NTC 1341 | Uniones Sanitarias (Campana x Campana) | NTC 1341 / NTC 1500	15000	10000	23	Sanitaria y aguas lluvias	3	Campana x Campana	Diámetro/conexión: 2"	t	2901693
178	Uniones Sanitarias 3"	Accesorios Sanitarios NTC 1341 | Uniones Sanitarias (Campana x Campana) | NTC 1341 / NTC 1500	15000	10000	868	Sanitaria y aguas lluvias	2	Campana x Campana	Diámetro/conexión: 3"	t	2901696
179	Uniones Sanitarias 4"	Accesorios Sanitarios NTC 1341 | Uniones Sanitarias (Campana x Campana) | NTC 1341 / NTC 1500	15000	10000	192	Sanitaria y aguas lluvias	2	Campana x Campana	Diámetro/conexión: 4"	t	2901700
180	Uniones Sanitarias 6"	Accesorios Sanitarios NTC 1341 | Uniones Sanitarias (Campana x Campana) | NTC 1341 / NTC 1500	15000	10000	685	Sanitaria y aguas lluvias	3	Campana x Campana	Diámetro/conexión: 6"	t	2901703
181	Uniones Sanitarias 8"	Accesorios Sanitarios NTC 1341 | Uniones Sanitarias (Campana x Campana) | NTC 1341 / NTC 1500	15000	10000	340	Sanitaria y aguas lluvias	2	Campana x Campana	Diámetro/conexión: 8"	t	2909778
182	Uniones Sanitarias 10"	Accesorios Sanitarios NTC 1341 | Uniones Sanitarias (Campana x Campana) | NTC 1341 / NTC 1500	15000	10000	495	Sanitaria y aguas lluvias	3	Campana x Campana	Diámetro/conexión: 10"	t	2903817
183	Codos 90° (1/4) 6"	Accesorios Sanitarios NTC 1341 | Codos 90° (1/4) (CxC y CxE) | NTC 1341 / NTC 1500	15000	10000	611	Sanitaria y aguas lluvias	4	CxC y CxE	Diámetro/conexión: 6"	t	2901224
184	Codos 90° (1/4) 8"	Accesorios Sanitarios NTC 1341 | Codos 90° (1/4) (CxC y CxE) | NTC 1341 / NTC 1500	15000	10000	553	Sanitaria y aguas lluvias	3	CxC y CxE	Diámetro/conexión: 8"	t	2909777
185	Codos 90° (1/4) 10"	Accesorios Sanitarios NTC 1341 | Codos 90° (1/4) (CxC y CxE) | NTC 1341 / NTC 1500	15000	10000	663	Sanitaria y aguas lluvias	1	CxC y CxE	Diámetro/conexión: 10"	t	2903802
186	Codos 45° (1/8) 6"	Accesorios Sanitarios NTC 1341 | Codos 45° (1/8) (CxC y CxE) | NTC 1341 / NTC 1500	15000	10000	923	Sanitaria y aguas lluvias	2	CxC y CxE	Diámetro/conexión: 6"	t	2901193
187	Codos 45° (1/8) 8"	Accesorios Sanitarios NTC 1341 | Codos 45° (1/8) (CxC y CxE) | NTC 1341 / NTC 1500	15000	10000	45	Sanitaria y aguas lluvias	1	CxC y CxE	Diámetro/conexión: 8"	t	2909776
188	Codos 45° (1/8) 10"	Accesorios Sanitarios NTC 1341 | Codos 45° (1/8) (CxC y CxE) | NTC 1341 / NTC 1500	15000	10000	815	Sanitaria y aguas lluvias	3	CxC y CxE	Diámetro/conexión: 10"	t	2903804
189	Codos 22.1/2° (1/16) 6"	Accesorios Sanitarios NTC 1341 | Codos 22.1/2° (1/16) (CxC y CxE) | NTC 1341 / NTC 1500	15000	10000	342	Sanitaria y aguas lluvias	3	CxC y CxE	Diámetro/conexión: 6"	t	2903450
190	Codos 22.1/2° (1/16) 8"	Accesorios Sanitarios NTC 1341 | Codos 22.1/2° (1/16) (CxC y CxE) | NTC 1341 / NTC 1500	15000	10000	410	Sanitaria y aguas lluvias	2	CxC y CxE	Diámetro/conexión: 8"	t	2903807
191	Codos 22.1/2° (1/16) 10"	Accesorios Sanitarios NTC 1341 | Codos 22.1/2° (1/16) (CxC y CxE) | NTC 1341 / NTC 1500	15000	10000	282	Sanitaria y aguas lluvias	5	CxC y CxE	Diámetro/conexión: 10"	t	2903808
192	Codos Reventilados 3x2"	Accesorios Sanitarios NTC 1341 | Codos Reventilados (Con salida ventilación) | NTC 1341 / NTC 1500	15000	10000	426	Sanitaria y aguas lluvias	5	Con salida ventilación	Diámetro/conexión: 3x2"	t	2901156
193	Codos Reventilados 4x2"	Accesorios Sanitarios NTC 1341 | Codos Reventilados (Con salida ventilación) | NTC 1341 / NTC 1500	15000	10000	78	Sanitaria y aguas lluvias	5	Con salida ventilación	Diámetro/conexión: 4x2"	t	2901157
194	Tees Sanitarias 6"	Accesorios Sanitarios NTC 1341 | Tees Sanitarias (Sencilla y Reducida) | NTC 1341 / NTC 1500	15000	10000	234	Sanitaria y aguas lluvias	4	Sencilla y Reducida	Diámetro/conexión: 6"	t	2902870
195	Tees Sanitarias 8"	Accesorios Sanitarios NTC 1341 | Tees Sanitarias (Sencilla y Reducida) | NTC 1341 / NTC 1500	15000	10000	745	Sanitaria y aguas lluvias	1	Sencilla y Reducida	Diámetro/conexión: 8"	t	2903799
196	Tees Sanitarias 10"	Accesorios Sanitarios NTC 1341 | Tees Sanitarias (Sencilla y Reducida) | NTC 1341 / NTC 1500	15000	10000	558	Sanitaria y aguas lluvias	1	Sencilla y Reducida	Diámetro/conexión: 10"	t	2903800
197	Sifones 180° y 135° 2"	Accesorios Sanitarios NTC 1341 | Sifones 180° y 135° (Con y sin tapón limpieza) | NTC 1341 / NTC 1500	15000	10000	912	Sanitaria y aguas lluvias	3	Con y sin tapón limpieza	Diámetro/conexión: 2"	t	2901291
198	Adaptadores de Limpieza 2"	Accesorios Sanitarios NTC 1341 | Adaptadores de Limpieza (Incluye tapón y caucho) | NTC 1341 / NTC 1500	15000	10000	725	Sanitaria y aguas lluvias	3	Incluye tapón y caucho	Diámetro/conexión: 2"	t	2900678
199	Adaptadores de Limpieza 3"	Accesorios Sanitarios NTC 1341 | Adaptadores de Limpieza (Incluye tapón y caucho) | NTC 1341 / NTC 1500	15000	10000	912	Sanitaria y aguas lluvias	5	Incluye tapón y caucho	Diámetro/conexión: 3"	t	2900680
200	Adaptadores de Limpieza 4"	Accesorios Sanitarios NTC 1341 | Adaptadores de Limpieza (Incluye tapón y caucho) | NTC 1341 / NTC 1500	15000	10000	815	Sanitaria y aguas lluvias	4	Incluye tapón y caucho	Diámetro/conexión: 4"	t	2900682
201	Adaptadores de Limpieza 6"	Accesorios Sanitarios NTC 1341 | Adaptadores de Limpieza (Incluye tapón y caucho) | NTC 1341 / NTC 1500	15000	10000	996	Sanitaria y aguas lluvias	2	Incluye tapón y caucho	Diámetro/conexión: 6"	t	2900686
202	Adaptadores de Limpieza 8"	Accesorios Sanitarios NTC 1341 | Adaptadores de Limpieza (Incluye tapón y caucho) | NTC 1341 / NTC 1500	15000	10000	115	Sanitaria y aguas lluvias	3	Incluye tapón y caucho	Diámetro/conexión: 8"	t	2905389
203	Adaptadores de Limpieza 10"	Accesorios Sanitarios NTC 1341 | Adaptadores de Limpieza (Incluye tapón y caucho) | NTC 1341 / NTC 1500	15000	10000	17	Sanitaria y aguas lluvias	5	Incluye tapón y caucho	Diámetro/conexión: 10"	t	2905390
204	Bujes Soldados 2x1.1/2"	Accesorios Sanitarios NTC 1341 | Bujes Soldados (Reducción en campana) | NTC 1341 / NTC 1500	15000	10000	357	Sanitaria y aguas lluvias	4	Reducción en campana	Diámetro/conexión: 2x1.1/2"	t	2901021
205	Bujes Soldados 4x3"	Accesorios Sanitarios NTC 1341 | Bujes Soldados (Reducción en campana) | NTC 1341 / NTC 1500	15000	10000	255	Sanitaria y aguas lluvias	2	Reducción en campana	Diámetro/conexión: 4x3"	t	2901033
206	Bujes Soldados 6x4"	Accesorios Sanitarios NTC 1341 | Bujes Soldados (Reducción en campana) | NTC 1341 / NTC 1500	15000	10000	841	Sanitaria y aguas lluvias	4	Reducción en campana	Diámetro/conexión: 6x4"	t	2901036
207	Bujes Soldados 8x4"	Accesorios Sanitarios NTC 1341 | Bujes Soldados (Reducción en campana) | NTC 1341 / NTC 1500	15000	10000	530	Sanitaria y aguas lluvias	1	Reducción en campana	Diámetro/conexión: 8x4"	t	2903811
208	Bujes Soldados 10x8"	Accesorios Sanitarios NTC 1341 | Bujes Soldados (Reducción en campana) | NTC 1341 / NTC 1500	15000	10000	30	Sanitaria y aguas lluvias	4	Reducción en campana	Diámetro/conexión: 10x8"	t	2903814
209	Juntas Expansión / Reparación 3"	Accesorios Sanitarios NTC 1341 | Juntas Expansión / Reparación (Hidrosello + Campana sold.) | NTC 1341 / NTC 1500	15000	10000	266	Sanitaria y aguas lluvias	3	Hidrosello + Campana sold.	Diámetro/conexión: 3"	t	2901258
210	Juntas Expansión / Reparación 4"	Accesorios Sanitarios NTC 1341 | Juntas Expansión / Reparación (Hidrosello + Campana sold.) | NTC 1341 / NTC 1500	15000	10000	365	Sanitaria y aguas lluvias	2	Hidrosello + Campana sold.	Diámetro/conexión: 4"	t	2901260
211	Juntas Expansión / Reparación 4"	Accesorios Sanitarios NTC 1341 | Juntas Expansión / Reparación (Hidrosello + Campana sold.) | NTC 1341 / NTC 1500	15000	10000	517	Sanitaria y aguas lluvias	5	Hidrosello + Campana sold.	Diámetro/conexión: 4"	t	2901688
212	Válvula Antirretorno Sanitaria 4"	Accesorios Sanitarios NTC 1341 | Válvula Antirretorno Sanitaria (Compuerta abatible + tapa) | NTC 1341 / NTC 1500	15000	10000	147	Sanitaria y aguas lluvias	3	Compuerta abatible + tapa	Diámetro/conexión: 4"	t	2903173
213	Válvula Antirretorno Sanitaria 6"	Accesorios Sanitarios NTC 1341 | Válvula Antirretorno Sanitaria (Compuerta abatible + tapa) | NTC 1341 / NTC 1500	15000	10000	14	Sanitaria y aguas lluvias	3	Compuerta abatible + tapa	Diámetro/conexión: 6"	t	2909008
214	Uniones PVC Presión	Uniones PVC Presión | Empalme recto de tubería | Unión: Campana soldada | Presión nominal varía según diámetro	15000	10000	787	Agua potable presión	1	NTC 1339 SCH 40	Diámetro/conexión: 1/2" a 4" (21-114 mm); Dimensiones/capacidad: {"Categoría / Accesorio": "Uniones PVC Presión", "Norma / Serie": "NTC 1339 SCH 40", "Rango Diámetros": "1/2" a 4" (21-114 mm)", "Presión Trabajo 23°C": "180 a 600 PSI (según Ø)", "Referencias Principales (1/2" a 4")": "2901635 (1/2"), 2901661 (3/4"), 2901616 (1"), 2901642 (2"), 2901667 (4")", "Aplicación": "Empalme recto de tubería", "Unión": "Campana soldada", "Observaciones Técnicas": "Presión nominal varía según diámetro"}	t	990000010
215	Codos 90° PVC Presión	Codos 90° PVC Presión | Cambio de dirección 90° | Unión: Campana soldada | Soportar individualmente en red	15000	10000	753	Agua potable presión	1	NTC 1339 SCH 40	Diámetro/conexión: 1/2" a 4" (21-114 mm); Dimensiones/capacidad: {"Categoría / Accesorio": "Codos 90° PVC Presión", "Norma / Serie": "NTC 1339 SCH 40", "Rango Diámetros": "1/2" a 4" (21-114 mm)", "Presión Trabajo 23°C": "180 a 600 PSI (según Ø)", "Referencias Principales (1/2" a 4")": "2901122 (1/2"), 2901144 (3/4"), 2901105 (1"), 2901127 (2"), 2901149 (4")", "Aplicación": "Cambio de dirección 90°", "Unión": "Campana soldada", "Observaciones Técnicas": "Soportar individualmente en red"}	t	990000011
216	Codos 45° PVC Presión	Codos 45° PVC Presión | Cambio de dirección 45° | Unión: Campana soldada | Menor pérdida de carga que 90°	15000	10000	167	Agua potable presión	2	NTC 1339 SCH 40	Diámetro/conexión: 1/2" a 4" (21-114 mm); Dimensiones/capacidad: {"Categoría / Accesorio": "Codos 45° PVC Presión", "Norma / Serie": "NTC 1339 SCH 40", "Rango Diámetros": "1/2" a 4" (21-114 mm)", "Presión Trabajo 23°C": "180 a 600 PSI (según Ø)", "Referencias Principales (1/2" a 4")": "2901074 (1/2"), 2901096 (3/4"), 2901064 (1"), 2901083 (2"), 2901100 (4")", "Aplicación": "Cambio de dirección 45°", "Unión": "Campana soldada", "Observaciones Técnicas": "Menor pérdida de carga que 90°"}	t	990000012
217	Tees y Tees Reducidas	Tees y Tees Reducidas | Derivación en T a 90° | Unión: Campana soldada | Tees reducidas en 3/4x1/2, 1x1/2, 1x3/4	15000	10000	98	Agua potable presión	1	NTC 1339 SCH 40	Diámetro/conexión: 1/2" a 4" / Red. 3/4"-1"; Dimensiones/capacidad: {"Categoría / Accesorio": "Tees y Tees Reducidas", "Norma / Serie": "NTC 1339 SCH 40", "Rango Diámetros": "1/2" a 4" / Red. 3/4"-1"", "Presión Trabajo 23°C": "180 a 600 PSI (según Ø)", "Referencias Principales (1/2" a 4")": "2901498 (1/2"), 2901519 (3/4"), 2901481 (1"), 2901538 (3/4x1/2")", "Aplicación": "Derivación en T a 90°", "Unión": "Campana soldada", "Observaciones Técnicas": "Tees reducidas en 3/4x1/2, 1x1/2, 1x3/4"}	t	990000013
218	Adaptadores Macho y Hembra	Adaptadores Macho y Hembra | Transición PVC a rosca metálica | Unión: Soldado x Roscado | No roscar directamente el tubo PVC	15000	10000	789	Agua potable presión	5	NTC 1339 SCH 40	Diámetro/conexión: 1/2" a 4" (21-114 mm); Dimensiones/capacidad: {"Categoría / Accesorio": "Adaptadores Macho y Hembra", "Norma / Serie": "NTC 1339 SCH 40", "Rango Diámetros": "1/2" a 4" (21-114 mm)", "Presión Trabajo 23°C": "180 a 600 PSI (según Ø)", "Referencias Principales (1/2" a 4")": "Macho: 2900779 (1/2")..2900807 (4") | Hembra: 2900714 (1/2")..2900749 (4")", "Aplicación": "Transición PVC a rosca metálica", "Unión": "Soldado x Roscado", "Observaciones Técnicas": "No roscar directamente el tubo PVC"}	t	990000014
219	Tapones Soldados y Roscados	Tapones Soldados y Roscados | Cierre terminal de línea | Unión: Campana o Rosca | Anclar extremos en pruebas hidrostáticas	15000	10000	700	Agua potable presión	4	NTC 1339 SCH 40	Diámetro/conexión: 1/2" a 4" (21-114 mm); Dimensiones/capacidad: {"Categoría / Accesorio": "Tapones Soldados y Roscados", "Norma / Serie": "NTC 1339 SCH 40", "Rango Diámetros": "1/2" a 4" (21-114 mm)", "Presión Trabajo 23°C": "180 a 600 PSI (según Ø)", "Referencias Principales (1/2" a 4")": "Sold: 2901390 (1/2")..2901435 (4") | Rosc: 2901388 (1/2")..2901434 (4")", "Aplicación": "Cierre terminal de línea", "Unión": "Campana o Rosca", "Observaciones Técnicas": "Anclar extremos en pruebas hidrostáticas"}	t	990000015
220	Bujes Soldados / Roscados	Bujes Soldados / Roscados | Reducción de diámetro en campana | Unión: Espigo x Campana/Rosca | Amplia combinación de reducciones	15000	10000	812	Agua potable presión	5	NTC 1339 SCH 40	Diámetro/conexión: 1/2x3/8" hasta 4x3"; Dimensiones/capacidad: {"Categoría / Accesorio": "Bujes Soldados / Roscados", "Norma / Serie": "NTC 1339 SCH 40", "Rango Diámetros": "1/2x3/8" hasta 4x3"", "Presión Trabajo 23°C": "180 a 600 PSI (según Ø)", "Referencias Principales (1/2" a 4")": "Sold: 2900995 (3/4x1/2")..2901014 (4x3") | Rosc: 2900990..2900976", "Aplicación": "Reducción de diámetro en campana", "Unión": "Espigo x Campana/Rosca", "Observaciones Técnicas": "Amplia combinación de reducciones"}	t	990000016
221	Unión Reparación Deslizante	Unión Reparación Deslizante | Reparación en líneas fijas | Unión: Deslizante con sello | Permite reparar tramos sin juego axial	15000	10000	463	Agua potable presión	1	Clase 200 PSI	Diámetro/conexión: 1/2" a 2" (21-60 mm); Dimensiones/capacidad: {"Categoría / Accesorio": "Unión Reparación Deslizante", "Norma / Serie": "Clase 200 PSI", "Rango Diámetros": "1/2" a 2" (21-60 mm)", "Presión Trabajo 23°C": "200 PSI a 23°C", "Referencias Principales (1/2" a 4")": "2903399 (1/2"), 2903401 (3/4"), 2903397 (1"), 2903398 (1.1/2"), 2903400 (2")", "Aplicación": "Reparación en líneas fijas", "Unión": "Deslizante con sello", "Observaciones Técnicas": "Permite reparar tramos sin juego axial"}	t	990000017
222	Universales y Válvulas Univ.	Universales y Válvulas Univ. | Desmontaje de equipos / bombas | Unión: Tuerca unión / Rosc / Sold | Ideal para mantenimiento de válvulas	15000	10000	471	Agua potable presión	5	NTC 1339 SCH 40	Diámetro/conexión: 1/2" a 2" (21-60 mm); Dimensiones/capacidad: {"Categoría / Accesorio": "Universales y Válvulas Univ.", "Norma / Serie": "NTC 1339 SCH 40", "Rango Diámetros": "1/2" a 2" (21-60 mm)", "Presión Trabajo 23°C": "180 a 600 PSI (según Ø)", "Referencias Principales (1/2" a 4")": "Univ: 2901679..2901800 | Válv Rosc: 2903408..2903410 | Sold: 2903407..2903409", "Aplicación": "Desmontaje de equipos / bombas", "Unión": "Tuerca unión / Rosc / Sold", "Observaciones Técnicas": "Ideal para mantenimiento de válvulas"}	t	990000018
223	Brida Ajustable PVC SCH 80	Brida Ajustable PVC SCH 80 | Transición bridada a otros materiales | Unión: Soldable + Tornillos | Anillo giratorio facilita alineación	15000	10000	680	Agua potable presión	3	Schedule 80	Diámetro/conexión: 3", 4" y 6"; Dimensiones/capacidad: {"Categoría / Accesorio": "Brida Ajustable PVC SCH 80", "Norma / Serie": "Schedule 80", "Rango Diámetros": "3", 4" y 6"", "Presión Trabajo 23°C": "150 PSI a 23°C", "Referencias Principales (1/2" a 4")": "2903783 (3", 4 orif, 0.73kg), 2903784 (4", 8 orif, 1.14kg), 2903785 (6", 8 orif, 1.76kg)", "Aplicación": "Transición bridada a otros materiales", "Unión": "Soldable + Tornillos", "Observaciones Técnicas": "Anillo giratorio facilita alineación"}	t	990000019
224	SoldaMax PVC (Cemento Solvente)	SoldaMax PVC (Cemento Solvente) | Unión química homogénea PVC | Unión: Aplicación con brocha | Rendimiento 1/4 Gal: 760 uniones 1/2", 45 de 4"	15000	10000	494	Agua potable presión	5	NTC 576	Diámetro/conexión: 1/128 Gal a 1/4 Gal; Dimensiones/capacidad: {"Categoría / Accesorio": "SoldaMax PVC (Cemento Solvente)", "Norma / Serie": "NTC 576", "Rango Diámetros": "1/128 Gal a 1/4 Gal", "Presión Trabajo 23°C": "400 PSI (16h fraguado)", "Referencias Principales (1/2" a 4")": "2909997 (1/128), 2909999 (1/64), 2909998 (1/32), 2910002 (1/16), 2910001 (1/8), 2910000 (1/4)", "Aplicación": "Unión química homogénea PVC", "Unión": "Aplicación con brocha", "Observaciones Técnicas": "Rendimiento 1/4 Gal: 760 uniones 1/2", 45 de 4""}	t	990000020
225	LimpiaMax (Limpiador Removedor)	LimpiaMax (Limpiador Removedor) | Limpieza y preparación de PVC/CPVC | Unión: Trapo limpio humedecido | No diluir la soldadura con limpiador	15000	10000	191	Agua potable presión	4	Complemento NTC 576	Diámetro/conexión: 28 gr a 760 gr (1/4 Gal); Dimensiones/capacidad: {"Categoría / Accesorio": "LimpiaMax (Limpiador Removedor)", "Norma / Serie": "Complemento NTC 576", "Rango Diámetros": "28 gr a 760 gr (1/4 Gal)", "Presión Trabajo 23°C": "N/A (Preparación)", "Referencias Principales (1/2" a 4")": "2902735 (28g), 2902738 (56g), 2902736 (112g), 2902739 (300g), 2902737 (760g)", "Aplicación": "Limpieza y preparación de PVC/CPVC", "Unión": "Trapo limpio humedecido", "Observaciones Técnicas": "No diluir la soldadura con limpiador"}	t	990000021
226	Uniones Sanitarias	Accesorios Sanitarios NTC 1341 | Uniones Sanitarias (Campana x Campana) | NTC 1341 / NTC 1500	15000	10000	736	Sanitaria y aguas lluvias	1	Campana x Campana	Diámetro/conexión: 1.1/2" a 10"; Dimensiones/capacidad: {"Familia de Accesorio": "Uniones Sanitarias", "Configuración": "Campana x Campana", "Diámetros Disponibles": "1.1/2" a 10"", "Referencias (1.1/2" a 4")": "2901690 (1.1/2"), 2901693 (2"), 2901696 (3"), 2901700 (4")", "Referencias (6" a 10")": "2901703 (6"), 2909778 (8"), 2903817 (10")", "Función Hidráulica": "Empalme recto de tramos", "Notas de Instalación": "Unión con SoldaMax PVC"}	t	990000022
227	Codos 90° (1/4)	Accesorios Sanitarios NTC 1341 | Codos 90° (1/4) (CxC y CxE) | NTC 1341 / NTC 1500	15000	10000	306	Sanitaria y aguas lluvias	2	CxC y CxE	Diámetro/conexión: 1.1/2" a 10"; Dimensiones/capacidad: {"Familia de Accesorio": "Codos 90° (1/4)", "Configuración": "CxC y CxE", "Diámetros Disponibles": "1.1/2" a 10"", "Referencias (1.1/2" a 4")": "CxC: 2901209..2901221 | CxE: 2901210..2901222", "Referencias (6" a 10")": "CxC: 2901224 (6"), 2909777 (8"), 2903802 (10")", "Función Hidráulica": "Cambio dirección 90°", "Notas de Instalación": "Fijar con abrazadera en cambios bruscos"}	t	990000023
228	Codos 45° (1/8)	Accesorios Sanitarios NTC 1341 | Codos 45° (1/8) (CxC y CxE) | NTC 1341 / NTC 1500	15000	10000	112	Sanitaria y aguas lluvias	2	CxC y CxE	Diámetro/conexión: 1.1/2" a 10"; Dimensiones/capacidad: {"Familia de Accesorio": "Codos 45° (1/8)", "Configuración": "CxC y CxE", "Diámetros Disponibles": "1.1/2" a 10"", "Referencias (1.1/2" a 4")": "CxC: 2901179..2901189 | CxE: 2901180..2901191", "Referencias (6" a 10")": "CxC: 2901193 (6"), 2909776 (8"), 2903804 (10")", "Función Hidráulica": "Cambio dirección 45°", "Notas de Instalación": "Recomendado en colectores horizontales"}	t	990000024
229	Codos 22.1/2° (1/16)	Accesorios Sanitarios NTC 1341 | Codos 22.1/2° (1/16) (CxC y CxE) | NTC 1341 / NTC 1500	15000	10000	232	Sanitaria y aguas lluvias	4	CxC y CxE	Diámetro/conexión: 2" a 10"; Dimensiones/capacidad: {"Familia de Accesorio": "Codos 22.1/2° (1/16)", "Configuración": "CxC y CxE", "Diámetros Disponibles": "2" a 10"", "Referencias (1.1/2" a 4")": "CxC: 2901162..2901167 | CxE: 2901163..2901168", "Referencias (6" a 10")": "CxC: 2903450 (6"), 2903807 (8"), 2903808 (10")", "Función Hidráulica": "Deflexión suave 22.5°", "Notas de Instalación": "Minimiza turbulencia y obstrucciones"}	t	990000025
230	Codos Reventilados	Accesorios Sanitarios NTC 1341 | Codos Reventilados (Con salida ventilación) | NTC 1341 / NTC 1500	15000	10000	269	Sanitaria y aguas lluvias	4	Con salida ventilación	Diámetro/conexión: 3x2" y 4x2"; Dimensiones/capacidad: {"Familia de Accesorio": "Codos Reventilados", "Configuración": "Con salida ventilación", "Diámetros Disponibles": "3x2" y 4x2"", "Referencias (1.1/2" a 4")": "2901156 (3x2"), 2901157 (4x2")", "Función Hidráulica": "Evacuación + columna ventilación", "Notas de Instalación": "Evita pérdida de sello hidráulico en sifones"}	t	990000026
231	Tees Sanitarias	Accesorios Sanitarios NTC 1341 | Tees Sanitarias (Sencilla y Reducida) | NTC 1341 / NTC 1500	15000	10000	865	Sanitaria y aguas lluvias	1	Sencilla y Reducida	Diámetro/conexión: 1.1/2" a 10"; Dimensiones/capacidad: {"Familia de Accesorio": "Tees Sanitarias", "Configuración": "Sencilla y Reducida", "Diámetros Disponibles": "1.1/2" a 10"", "Referencias (1.1/2" a 4")": "Senc: 2901558..2901567 | Red: 2901543..2901550", "Referencias (6" a 10")": "Senc: 2902870 (6"), 2903799 (8"), 2903800 (10")", "Función Hidráulica": "Derivación sanitaria curva", "Notas de Instalación": "Flujo dirigido para evitar contraflujo"}	t	990000027
232	Tees Sanitarias Dobles	Accesorios Sanitarios NTC 1341 | Tees Sanitarias Dobles (Doble y Doble Reducida) | NTC 1341 / NTC 1500	15000	10000	625	Sanitaria y aguas lluvias	3	Doble y Doble Reducida	Diámetro/conexión: 1.1/2" a 4"; Dimensiones/capacidad: {"Familia de Accesorio": "Tees Sanitarias Dobles", "Configuración": "Doble y Doble Reducida", "Diámetros Disponibles": "1.1/2" a 4"", "Referencias (1.1/2" a 4")": "Doble: 2901469..2901476 | Red: 2901460..2901466", "Función Hidráulica": "Doble acometida opuesta", "Notas de Instalación": "Ideal para baterías sanitarias"}	t	990000028
233	Yees Sanitarias (45°)	Accesorios Sanitarios NTC 1341 | Yees Sanitarias (45°) (Sencilla y Reducida) | NTC 1341 / NTC 1500	15000	10000	247	Sanitaria y aguas lluvias	4	Sencilla y Reducida	Diámetro/conexión: 2" a 10"; Dimensiones/capacidad: {"Familia de Accesorio": "Yees Sanitarias (45°)", "Configuración": "Sencilla y Reducida", "Diámetros Disponibles": "2" a 10"", "Referencias (1.1/2" a 4")": "Senc: 2901748..2901755 | Red: 2901738..2901743", "Referencias (6" a 10")": "6": 2901758 | 8": 2903794 | 10": 2903798", "Función Hidráulica": "Empalme oblicuo a 45°", "Notas de Instalación": "Obligatoria en unión de bajantes a colectores"}	t	990000029
234	Yees Sanitarias Dobles	Accesorios Sanitarios NTC 1341 | Yees Sanitarias Dobles (Doble y Doble Reducida) | NTC 1341 / NTC 1500	15000	10000	112	Sanitaria y aguas lluvias	3	Doble y Doble Reducida	Diámetro/conexión: 2" a 4"; Dimensiones/capacidad: {"Familia de Accesorio": "Yees Sanitarias Dobles", "Configuración": "Doble y Doble Reducida", "Diámetros Disponibles": "2" a 4"", "Referencias (1.1/2" a 4")": "Doble: 2901729..2901734 | Red: 2901721..2901726", "Función Hidráulica": "Doble empalme oblicuo 45°", "Notas de Instalación": "Mejora hidráulica en colectores"}	t	990000030
235	Sifones 180° y 135°	Accesorios Sanitarios NTC 1341 | Sifones 180° y 135° (Con y sin tapón limpieza) | NTC 1341 / NTC 1500	15000	10000	118	Sanitaria y aguas lluvias	4	Con y sin tapón limpieza	Diámetro/conexión: 1.1/2" a 4"; Dimensiones/capacidad: {"Familia de Accesorio": "Sifones 180° y 135°", "Configuración": "Con y sin tapón limpieza", "Diámetros Disponibles": "1.1/2" a 4"", "Referencias (1.1/2" a 4")": "180°: 2901291 (2") | Con tapón: 2901286, 2901292 | 135°: 2901281, 2901283", "Función Hidráulica": "Sello hidráulico contra malos olores", "Notas de Instalación": "135° no incluye codo de 90°"}	t	990000031
236	Adaptadores de Limpieza	Accesorios Sanitarios NTC 1341 | Adaptadores de Limpieza (Incluye tapón y caucho) | NTC 1341 / NTC 1500	15000	10000	536	Sanitaria y aguas lluvias	1	Incluye tapón y caucho	Diámetro/conexión: 2" a 10"; Dimensiones/capacidad: {"Familia de Accesorio": "Adaptadores de Limpieza", "Configuración": "Incluye tapón y caucho", "Diámetros Disponibles": "2" a 10"", "Referencias (1.1/2" a 4")": "2900678 (2"), 2900680 (3"), 2900682 (4")", "Referencias (6" a 10")": "2900686 (6"), 2905389 (8"), 2905390 (10")", "Función Hidráulica": "Punto de inspección y sondeado", "Notas de Instalación": "Instalar al inicio de redes en primer piso"}	t	990000032
237	Tapones Prueba y Roscados	Accesorios Sanitarios NTC 1341 | Tapones Prueba y Roscados (Prueba estanqueidad / Rosca) | NTC 1341 / NTC 1500	15000	10000	38	Sanitaria y aguas lluvias	1	Prueba estanqueidad / Rosca	Diámetro/conexión: 1.1/2" a 10"; Dimensiones/capacidad: {"Familia de Accesorio": "Tapones Prueba y Roscados", "Configuración": "Prueba estanqueidad / Rosca", "Diámetros Disponibles": "1.1/2" a 10"", "Referencias (1.1/2" a 4")": "Prueba: 2901437..2901443 | Rosc: 2901347..2901350", "Referencias (6" a 10")": "Prueba 6": 2905559 | Tapón 8"/10": 2903809/10", "Función Hidráulica": "Pruebas hasta 5 pisos / Cierre", "Notas de Instalación": "Tapón prueba solo hasta 5 pisos de columna"}	t	990000033
238	Bujes Soldados	Accesorios Sanitarios NTC 1341 | Bujes Soldados (Reducción en campana) | NTC 1341 / NTC 1500	15000	10000	683	Sanitaria y aguas lluvias	1	Reducción en campana	Diámetro/conexión: 2x1.1/2" a 10x8"; Dimensiones/capacidad: {"Familia de Accesorio": "Bujes Soldados", "Configuración": "Reducción en campana", "Diámetros Disponibles": "2x1.1/2" a 10x8"", "Referencias (1.1/2" a 4")": "2901021 (2x1.1/2")..2901033 (4x3")", "Referencias (6" a 10")": "2901036 (6x4"), 2903811 (8x4"), 2903814 (10x8")", "Función Hidráulica": "Reducción de diámetro", "Notas de Instalación": "Soldar con cemento solvente PVC"}	t	990000034
239	Juntas Expansión / Reparación	Accesorios Sanitarios NTC 1341 | Juntas Expansión / Reparación (Hidrosello + Campana sold.) | NTC 1341 / NTC 1500	15000	10000	929	Sanitaria y aguas lluvias	4	Hidrosello + Campana sold.	Diámetro/conexión: 3", 4" y 6"; Dimensiones/capacidad: {"Familia de Accesorio": "Juntas Expansión / Reparación", "Configuración": "Hidrosello + Campana sold.", "Diámetros Disponibles": "3", 4" y 6"", "Referencias (1.1/2" a 4")": "Junta Exp: 2901258 (3"), 2901260 (4") | Unión Rep: 2901688 (4")", "Referencias (6" a 10")": "Junta Exp 6": 2902730", "Función Hidráulica": "Absorbe dilatación térmica (0.08 mm/m/°C)", "Notas de Instalación": "Instalar 1 junta por piso en bajantes fijas"}	t	990000035
240	Válvula Antirretorno Sanitaria	Accesorios Sanitarios NTC 1341 | Válvula Antirretorno Sanitaria (Compuerta abatible + tapa) | NTC 1341 / NTC 1500	15000	10000	989	Sanitaria y aguas lluvias	3	Compuerta abatible + tapa	Diámetro/conexión: 4" y 6"; Dimensiones/capacidad: {"Familia de Accesorio": "Válvula Antirretorno Sanitaria", "Configuración": "Compuerta abatible + tapa", "Diámetros Disponibles": "4" y 6"", "Referencias (1.1/2" a 4")": "2903173 (4")", "Referencias (6" a 10")": "2909008 (6")", "Función Hidráulica": "Impide reflujo y paso de roedores", "Notas de Instalación": "Instalación horizontal, pendiente máx. 2.35%"}	t	990000036
\.

COPY aqua_nova.productos_has_ventas (phv_id, ven_id, prod_id, phv_cantidad, phv_precio_unitario, phv_subtotal, created_at) FROM stdin;
\.

COPY aqua_nova.proveedores (prov_id, prov_nombre, prov_email, prov_telefono, prov_direccion, prov_ciudad, prov_pais, prov_contacto, prov_estado, created_at, updated_at) FROM stdin;
1	PAVCO	L.pavco@test.com	3012459875	Kr 123 #45A-67	Cali	Colombia	Luis Andrade	activo	2026-11-23 17:37:13.771718	2026-11-23 17:37:13.771718
2	Acua-city	acua-provedoores@test.com	3028574698	Ciudad Juarez #85-79	Ciudad de México	Mexico	Diego Rivera	activo	2026-11-23 17:39:24.680066	2026-11-23 17:39:24.680066
3	Saico S.A.S	Siaco-proveedores@test.com	3102587496	Kl 95 Sur #21-0	Bogotá	Colombia	Leidy Alzate	activo	2026-11-23 17:40:55.381452	2026-11-23 17:40:55.381452
4	Grifco	Grifco-bodega@test.com	3214662867	Av. La dorada #57-32	Boyacá	Colombia	Jenny Arias	activo	2026-11-23 17:45:01.958966	2026-11-23 17:45:01.958966
5	Tubos de Colomba	tubco-ventas@test.com	3169857410	Transversal Norte #25-198	Bogotá	Colombia	Sandra Lopéz	activo	2026-11-23 17:46:40.560178	2026-11-23 17:46:40.560178
\.

COPY aqua_nova."ticketAgente" (ticket_id, "ticket_usuarioID", ticket_consulta, "ticket_estadoConsulta", "ticket_estadoTicket", ticket_timestamp) FROM stdin;
1	37	Para un apartamento de 25 metros cuadrados en un primer piso, cómo puedo almacenar agua de manera más eficiente	activa	t	2026-12-05 18:38:17.356
2	37	Para un apartamento de 25 metros cuadrados en un primer piso, cómo puedo almacenar agua de manera más eficiente	error	t	2026-12-07 18:43:34.483
3	37	Para un apartamento de 25 metros cuadrados en un primer piso, cómo puedo almacenar agua de manera más eficiente	activa	t	2026-12-07 18:43:51.156
4	37	Para un apartamento de 25 metros cuadrados en un primer piso, cómo puedo almacenar agua de manera más eficiente	error	t	2026-12-08 02:25:22.488
5	39	Para una obra de construcción de apartamentos de 25 metros cuadrados, requiero una instalación de tanques que puedan permitirles a la cocina ahorrar agua o almacenar reservas de agua	error	t	2026-12-08 17:59:28.368
6	39	Para una obra de construcción de apartamentos de 25 metros cuadrados, requiero una instalación de tanques que puedan permitirles a la cocina ahorrar agua o almacenar reservas de agua	error	t	2026-12-08 18:13:23.579
7	39	Para una obra de construcción de apartamentos de 25 metros cuadrados, requiero una instalación de tanques que puedan permitirles a la cocina ahorrar agua o almacenar reservas de agua	activa	t	2026-12-08 18:13:45.511
8	39	Para una obra de construcción de apartamentos de 25 metros cuadrados, requiero una instalación de tanques que puedan permitirles a la cocina ahorrar agua o almacenar reservas de agua	activa	t	2026-12-08 20:17:38.128
\.

COPY aqua_nova.usuarios (usu_id, usu_nombre, usu_email, usu_contrasena, usu_rol, usu_activo) FROM stdin;
33	Administrador principal	admin@correo.com	$2b$12$N/AaLUc0/DC4KPsRp.jQr.tYFyZF/m5aYkyCWX0mRuxPH1Rr2/bHC	admin	t
35	Admin prueba	adminprincipal@aquanova.com	$2b$12$HGcMpnXQjD5wuoZfujICHu7GqbPHFOrb7ddpg20sHydRkN22MYqWK	cliente	t
36	Administrador Financiero	admin2principal@aquanova.com	$2b$12$ppwUtlqIh7ho3tX1Au94ne7CRZqT0EMak9hHR9STxajSMhnyz7EsO	admin	t
37	Cliente prueba	cliente@correo.com	$2b$12$Y5YIYPPjb3iuC5gG3xMNhuqxh3TFw4V2OvlkZOA4boh1f37JHUvly	cliente	t
38	Cliente secundario	cliente2@correo.com	$2b$12$vnRJ/NipK9xLJg7HPJcNqO.zlbtZN0xJCcVmkckcfQStAbgiN9Axi	cliente	t
39	Cliente	correocliente@test.com	$2b$12$f5nKoxkA//JINfFoHsdVqeItCbMx00rSKS8FhbMYk7ObcLiclEuEW	cliente	t
\.

COPY aqua_nova.ventas (ven_id, ven_total, ven_cantidad, ven_fecha, usu_id, cli_id) FROM stdin;
\.

SELECT pg_catalog.setval('aqua_nova.auditoria_usuarios_id_seq', 17, true);

SELECT pg_catalog.setval('aqua_nova.clientes_cli_id_seq', 6, true);

SELECT pg_catalog.setval('aqua_nova.compra_has_productos_chp_id_seq', 1, false);

SELECT pg_catalog.setval('aqua_nova.compras_cpr_id_seq', 2, true);

SELECT pg_catalog.setval('aqua_nova.costos_cos_id_seq', 8, true);

SELECT pg_catalog.setval('aqua_nova.empleados_emp_id_seq', 5, true);

SELECT pg_catalog.setval('aqua_nova.facturas_fac_id_seq', 5, true);

SELECT pg_catalog.setval('aqua_nova.gastos_gas_id_seq', 6, true);

SELECT pg_catalog.setval('aqua_nova.ingresos_ing_id_seq', 7, true);

SELECT pg_catalog.setval('aqua_nova.migrations_id_seq', 2, true);

SELECT pg_catalog.setval('aqua_nova.productos_has_ventas_phv_id_seq', 1, false);

SELECT pg_catalog.setval('aqua_nova.productos_prod_id_seq', 241, true);

SELECT pg_catalog.setval('aqua_nova.proveedores_prov_id_seq', 9, true);

SELECT pg_catalog.setval('aqua_nova."ticketAgente_ticket_id_seq"', 8, true);

SELECT pg_catalog.setval('aqua_nova.usuarios_usu_id_seq', 39, true);

SELECT pg_catalog.setval('aqua_nova.ventas_ven_id_seq', 5, true);
