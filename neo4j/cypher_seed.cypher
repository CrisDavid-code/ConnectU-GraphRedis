// === Neo4j ===
// Red social universitaria ConnectU

CREATE 
  (david:Estudiante {nombre:"David Aguilar"}),
  (maria:Estudiante {nombre:"María López"}),
  (andres:Estudiante {nombre:"Andrés Ruiz"}),
  (carlos:Profesor {nombre:"Carlos García"}),
  (curso1:Curso {nombre:"Bases de Datos II"}),
  (curso2:Curso {nombre:"Arquitectura de Computadoras"}),
  (g1:GrupoDeEstudio {nombre:"Análisis de Datos"}),
  (g2:GrupoDeEstudio {nombre:"NoSQL Avanzado"}),

  (david)-[:SIGUE {desde: date()}]->(maria),
  (andres)-[:SIGUE {desde: date()}]->(david),

  (david)-[:PERTENECE_A {desde: date()}]->(g1),
  (maria)-[:PERTENECE_A {desde: date()}]->(g1),
  (andres)-[:PERTENECE_A {desde: date()}]->(g2),

  (g1)-[:ASOCIADO_A]->(curso1),
  (g2)-[:ASOCIADO_A]->(curso1),

  (david)-[:RECOMIENDA {comentario:"Excelente"}]->(carlos),
  (maria)-[:RECOMIENDA {comentario:"Muy claro"}]->(carlos);



// === Grafo ===
MATCH (n) RETURN n;



// === Consultas ===

// a) Compañeros de grupo de "David Aguilar"
MATCH (e:Estudiante {nombre:"David Aguilar"})-[:PERTENECE_A]->(g:GrupoDeEstudio)
MATCH (comp:Estudiante)-[:PERTENECE_A]->(g)
WHERE comp <> e
RETURN DISTINCT comp.nombre AS CompañerosDeGrupo;

// b) Contar cuántos estudiantes recomiendan al profesor "Carlos García"
MATCH (:Estudiante)-[:RECOMIENDA]->(p:Profesor {nombre:"Carlos García"})
RETURN count(*) AS Recomendaciones;

// c) Obtener los grupos asociados al curso "Bases de Datos II"
MATCH (g:GrupoDeEstudio)-[:ASOCIADO_A]->(c:Curso {nombre:"Bases de Datos II"})
RETURN g.nombre AS GrupoAsociado;

// d) A quién sigue "David Aguilar"
MATCH (:Estudiante {nombre:"David Aguilar"})-[:SIGUE]->(otro:Estudiante)
RETURN otro.nombre AS SigueA;
