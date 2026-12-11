import { DataSource } from "typeorm";
import * as dotenv from "dotenv";
import { User } from "../entities/user.js";
import { Producto } from "../entities/producto.js";
import { Ingresos } from "../entities/ingresos.js";
import { Gastos } from "../entities/gastos.js";
import { Costos } from "../entities/costos.js";
import { Compras } from "../entities/compras.js";
import { Proveedor } from "../entities/proveedor.js";
import { Cliente } from "../entities/cliente.js";
import { Empleado } from "../entities/empleado.js";
import { Venta } from "../entities/venta.js";
import { Factura } from "../entities/factura.js";
import { ticketAgente } from "../entities/ticketAgente.js";
import { DropProductoReferencia1795881660000 } from "../migrations/1795881660000-DropProductoReferencia.js";
import { AddUserLogicalDelete1795890960000 } from "../migrations/1795890960000-AddUserLogicalDelete.js";
import { VentasIdAutomatico1796000000000 } from "../migrations/1796000000000-VentasIdAutomatico.js";
import envs from "./environment-vars.js";
dotenv.config();
export const AppDataSource= new DataSource({
    type:"postgres",
    host: envs.DB_HOST,
    port: Number(envs.DB_PORT),
    username:envs.DB_USER,
    password:envs.DB_PASSWORD,
    database:envs.DB_NAME,
    schema:"aqua_nova",
    synchronize: false, //no se usa en prod 
    logging:true,
    entities:[User, Producto, Ingresos,Gastos,Costos,Compras, Proveedor, Cliente, Empleado, Venta, Factura, ticketAgente],
    migrations:[DropProductoReferencia1795881660000, AddUserLogicalDelete1795890960000, VentasIdAutomatico1796000000000]
});

//conetar a la DB
export const connectDB=async ()=>  {
    try {
        await AppDataSource.initialize();
        console.log("connectado a la base de datos");
    } catch (error) {
        console.log(error);
        process.exit(1);    //algo ha fallado en el proceso normal cuando sale 1
    }
}