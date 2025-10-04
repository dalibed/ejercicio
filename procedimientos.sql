DELIMITER $$

-- Inscribir un estudiante en un curso 

drop procedure if exists sp_inscribir_estudiante $$
create procedure sp_inscribir_estudiante(
    in p_id_estudiante int,
    in p_id_curso int,
    in p_fecha date
)
begin
    insert into Inscripciones (id_estudiante, id_curso, fecha_inscripcion)
    values (p_id_estudiante, p_id_curso, p_fecha);

    select last_insert_id() as id_inscripcion;
end $$

-- Calcular el promedio de notas de un estudiante 
drop procedure if exists sp_promedio_notas_estudiante $$
create procedure sp_promedio_notas_estudiante(
    in p_id_estudiante int

)
begin
    select avg(nota) as promedio_notas
    from Calificaciones
    where id_inscripcion in (
        select id_inscripcion
        from Inscripciones
        where id_estudiante = p_id_estudiante
    );
end $$

-- Obtener la lista de cursos en los que está inscrito un estudiante 
drop procedure if exists sp_cursos_estudiante $$
create procedure sp_cursos_estudiante(
    in p_id_estudiante int
)
begin
    select id_curso, fecha_inscripcion
    from Inscripciones
    where id_estudiante = p_id_estudiante
    order by  fecha_inscripcion desc;
end $$

-- 4 Actualizar la calificación de un estudiante en un curso 
drop procedure if exists sp_actualizar_calificacion $$
create procedure sp_actualizar_calificacion(
    in p_id_estudiante int,
    in p_id_curso int,
    in p_nueva_nota decimal(5,2),
    in p_fecha date
)
begin
    update Calificaciones
    set nota = p_nueva_nota,
        fecha_evaluacion = p_fecha
    where id_inscripcion = (
        select id_inscripcion
        from Inscripciones
        where id_estudiante = p_id_estudiante
          and id_curso = p_id_curso
        limit 1
    );
    select row_count() as filas_afectadas;
end $$

-- Eliminar la inscripción de un estudiante en un curso 
drop procedure if exists sp_eliminar_inscripcion $$
create procedure sp_eliminar_inscripcion(
    in p_id_estudiante int,
    in p_id_curso int
)
begin
    delete from Calificaciones
    where id_inscripcion = (
        select id_inscripcion
        from Inscripciones
        where id_estudiante = p_id_estudiante
          and id_curso = p_id_curso
        limit 1
    );

    delete from  Inscripciones
    where id_estudiante = p_id_estudiante
      and id_curso = p_id_curso;

    select row_count() as filas_afectadas;
end $$

DELIMITER ;

CALL sp_inscribir_estudiante(1, 2, '2025-04-15');
CALL sp_promedio_notas_estudiante(1);
CALL sp_cursos_estudiante(2);
CALL sp_actualizar_calificacion(1, 1, 95.5, '2025-04-20');
CALL sp_eliminar_inscripcion(1, 1);