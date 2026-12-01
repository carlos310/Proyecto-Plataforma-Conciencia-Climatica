//intermediario que se usa para validar antes de llegar antes de llegar a la ruta original eso es un middleware (para este caso se va a validar el token dado por JWT)
import {Request, Response, NextFunction} from  "express";
import { AuthAppplication } from "../../app/AuthApplication.js";
import { UserAdapter } from "../adapter/userAdapter.js";

const userAdapter = new UserAdapter();

export async function authenticateToken(req:Request, res:Response, next:NextFunction):Promise<void>{
    const authHeader= req.headers["authorization"];//en el token se pasa un json que iene como clave authorization por eso se usa con el fin de traerlo propiamente
    const token= authHeader&&authHeader.split(" ")[1];//con esto se separa y se obtiene el token
    if(!token){
        res.status(401).json({error:"ERROR EN AUTENTICACIÓN"});
        return;
    }

    let payload: any;
    try {
        payload=AuthAppplication.verifyToken(token);
    } catch (error) {
        res.status(403).json({error:"Token invalido o expirado"});
        return;
    }

    try {
        const user=await userAdapter.getUserById(payload.id);
        if(!user){
            res.status(401).json({error:"Usuario inactivo o no encontrado"});
            return;
        }
        (req as any).user={...payload, rol:user.rol};
        next();
    } catch (error) {
        res.status(500).json({error:"Error al validar el usuario"});
    }
}

//revisa el rol que viene dentro del token; debe usarse después de authenticateToken
export function authorizeRoles(...roles:string[]){
    return (req:Request, res:Response, next:NextFunction):void=>{
        //el rol se compara sin importar mayúsculas: "Admin", "ADMIN" y "admin" son el mismo rol
        const rol=String((req as any).user?.rol??"").trim().toLowerCase();
        if(!rol||!roles.includes(rol)){
            res.status(403).json({error:"No tienes permisos para esta acción"});
            return;
        }
        next();
    };
}

//empleado y admin pueden crear registros
export const empleadoOAdmin=authorizeRoles("empleado","admin");
//solo admin puede editar, borrar o consultar registros internos
export const soloAdmin=authorizeRoles("admin");
