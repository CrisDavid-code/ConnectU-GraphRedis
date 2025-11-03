# ConnectU — Neo4j + Redis

Modelar una red social universitaria con **Neo4j** grafos y usar **Redis** para datos temporales

## Requisitos

- Neo4j Desktop o Neo4j server local.
- Docker Desktop (para Redis).
- PowerShell / Terminal.

---

## Cómo ejecutar

### 1) Levantar Neo4j
1. Abrir **Neo4j Desktop** → crear/abrir instancia local y arrancarla (RUNNING).
2. Ir a **Query** (explorador Cypher).

#### Cargar datos (pegar y ejecutar en el editor Cypher)
```cypher
// Datos ConnectU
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
```

#### Ver el grafo
```cypher
MATCH (n) RETURN n;
```

### 2) Consultas Cypher solicitadas

**a) Compañeros de grupo de “David Aguilar”**
```cypher
MATCH (e:Estudiante {nombre:"David Aguilar"})-[:PERTENECE_A]->(g:GrupoDeEstudio)
MATCH (comp:Estudiante)-[:PERTENECE_A]->(g)
WHERE comp <> e
RETURN DISTINCT comp.nombre AS CompañerosDeGrupo;
```

**b) ¿Cuántos estudiantes recomiendan al profesor “Carlos García”?**
```cypher
MATCH (:Estudiante)-[:RECOMIENDA]->(p:Profesor {nombre:"Carlos García"})
RETURN count(*) AS Recomendaciones;
```

**c) Grupos asociados al curso “Bases de Datos II”**
```cypher
MATCH (g:GrupoDeEstudio)-[:ASOCIADO_A]->(c:Curso {nombre:"Bases de Datos II"})
RETURN g.nombre AS GrupoAsociado;
```

**d) A quién sigue “David Aguilar”**
```cypher
MATCH (:Estudiante {nombre:"David Aguilar"})-[:SIGUE]->(otro:Estudiante)
RETURN otro.nombre AS SigueA;
```

Resultados
- Compañeros de grupo de David  “María López”.  
- Recomendaciones a Carlos García  `2`.  
- Grupos asociados a “Bases de Datos II”  “Análisis de Datos”, “NoSQL Avanzado”.  
- David sigue a  “María López”.

---

## Redis 

### 1) Levantar Redis con Docker
```powershell
docker run --name redis_connectu -d -p 6379:6379 redis
docker exec -it redis_connectu redis-cli
```

### 2) Insertar datos
```text
HSET estudiante:1 nombre "David Aguilar" edad "28" carrera "Ingeniería de Sistemas"
LPUSH estudiante:1:cursos "Bases de Datos II" "NoSQL Avanzado" "Arquitectura de Computadoras"
ZADD grupos_populares 100 "Análisis de Datos" 80 "NoSQL Avanzado" 70 "Machine Learning"
```

### 3) Consultar datos
```text
HGETALL estudiante:1
LRANGE estudiante:1:cursos 0 2
ZREVRANGE grupos_populares 0 2 WITHSCORES
```

---

## Sección I — Conceptos (mis respuestas)

**1) ¿Qué es una base de datos de grafos y dos ventajas vs relacional?**  
Una BD de grafos almacena **nodos** (entidades) y **relaciones** explícitas entre nodos, ambas con propiedades. A diferencia de una relacional, las conexiones no se hacen por joins costosos sino por relaciones indexadas. Las principales ventajas son:  
- Consultas de **conectividad** más rápidas.  
- **Modelado flexible** sin esquema rígido.

**2) ¿Qué resuelve Redis y por qué clave-valor?**  
Redis es ideal para **acceso ultra-rápido** a datos en memoria (sesiones, colas, rankings, listas). Se clasifica como **clave-valor** porque cada dato se guarda con una clave única que apunta a un valor.

**3) Diferencia entre nodo y relación en Neo4j**  
El **nodo** representa una entidad (Estudiante, Profesor, Curso). La **relación** conecta dos nodos con un tipo y dirección y puede tener propiedades.

**4) Propiedades en Neo4j y uso en una red social**  
Las **propiedades** son pares clave-valor en nodos o relaciones (ej. `nombre`, `fecha`). En ConnectU se usan para guardar cuándo un estudiante sigue a otro o comentarios en una recomendación.

---

## Sección III — Diseño avanzado

**1) Recomendaciones personalizadas en Neo4j**  
Modelaría intereses como nodos `(:Interes {tag})` conectados con `(:Estudiante)-[:LE_INTERESA]->(:Interes)` y `(:GrupoDeEstudio)-[:TRATA]->(:Interes)`. Luego recomendaría grupos con un `MATCH` que cruce intereses y también relaciones sociales.

**2) Estrategia Neo4j + Redis**  
Calcular recomendaciones con Cypher y **cachearlas** en Redis (por usuario) como `ZSET`. Refrescarlas al cambiar intereses o membresías. Redis serviría también para listas de grupos visitados.

**3) ¿Por qué no relacional?**  
Porque las consultas dependen de **relaciones y caminos**. En SQL requeriría muchos joins y tendría bajo rendimiento con datos conectados.

---

## Video
📎 Link: https://universidaddavincid-my.sharepoint.com/:v:/g/personal/202301199_estudiante_udv_edu_gt/ETOn9tlhIz1Lgp3WSaanMywBThHR7Gssue1J09XBe_63zg?nav=eyJyZWZlcnJhbEluZm8iOnsicmVmZXJyYWxBcHAiOiJTdHJlYW1XZWJBcHAiLCJyZWZlcnJhbFZpZXciOiJTaGFyZURpYWxvZy1MaW5rIiwicmVmZXJyYWxBcHBQbGF0Zm9ybSI6IldlYiIsInJlZmVycmFsTW9kZSI6InZpZXcifX0%3D&e=3GJ3MO
