"""
Interval SQL Rewriter

This module provides SQL rewriting capabilities to handle interval type operations
that are not natively supported by DataFusion/Ibis but are supported by PostgreSQL.

Specifically, it rewrites AVG(interval_column) to AVG(EXTRACT(EPOCH FROM interval_column))
to work around DataFusion's limitation.
"""

import re
import sqlglot
from sqlglot import exp
from loguru import logger


class IntervalRewriter:
    """
    Rewrites SQL queries to handle interval type operations.
    
    Currently handles:
    - AVG(interval_column) -> AVG(EXTRACT(EPOCH FROM interval_column))
    """
    
    def __init__(self, manifest_str: str):
        """
        Initialize the interval rewriter.
        
        Args:
            manifest_str: Base64 encoded manifest containing column type information
        """
        self.manifest_str = manifest_str
        self._interval_columns = self._extract_interval_columns()
    
    def _extract_interval_columns(self) -> set:
        """
        Extract interval column names from the manifest.
        
        Returns:
            Set of column names that have INTERVAL type
        """
        import base64
        import orjson
        
        try:
            manifest = orjson.loads(base64.b64decode(self.manifest_str))
            interval_cols = set()
            
            for model in manifest.get("models", []):
                for column in model.get("columns", []):
                    if column.get("type", "").upper() == "INTERVAL":
                        # Store both simple name and qualified name
                        col_name = column["name"]
                        model_name = model["name"]
                        interval_cols.add(col_name)
                        interval_cols.add(f"{model_name}.{col_name}")
            
            logger.debug(f"Found interval columns: {interval_cols}")
            return interval_cols
        except Exception as e:
            logger.warning(f"Failed to extract interval columns: {e}")
            return set()
    
    def rewrite(self, sql: str) -> str:
        """
        Rewrite SQL to handle interval operations.
        
        Args:
            sql: Original SQL query
            
        Returns:
            Rewritten SQL query with interval operations converted
        """
        if not self._interval_columns:
            return sql
        
        try:
            # Parse SQL
            parsed = sqlglot.parse_one(sql, read="postgres")
            
            # Transform AVG(interval_column) expressions
            transformed = self._transform_avg_interval(parsed)
            
            # Generate SQL back
            rewritten_sql = transformed.sql(dialect="postgres")
            
            if rewritten_sql != sql:
                logger.debug(f"Interval rewrite:\nOriginal: {sql}\nRewritten: {rewritten_sql}")
            
            return rewritten_sql
        except Exception as e:
            logger.warning(f"Failed to rewrite interval SQL: {e}")
            return sql
    
    def _transform_avg_interval(self, node: exp.Expression) -> exp.Expression:
        """
        Transform AVG(interval_column) to AVG(EXTRACT(EPOCH FROM interval_column)).
        
        Args:
            node: SQL expression tree node
            
        Returns:
            Transformed expression tree
        """
        # Recursively transform all nodes
        for child in node.iter_expressions():
            self._transform_avg_interval(child)
        
        # Check if this is an AVG function
        if isinstance(node, exp.Avg):
            # Get the argument to AVG
            arg = node.this
            
            # Check if it's a column reference
            if isinstance(arg, exp.Column):
                col_name = arg.name
                table_name = arg.table if hasattr(arg, 'table') and arg.table else None
                
                # Check if this column is an interval type
                is_interval = (
                    col_name in self._interval_columns or
                    (table_name and f"{table_name}.{col_name}" in self._interval_columns)
                )
                
                if is_interval:
                    # Replace AVG(interval_col) with AVG(EXTRACT(EPOCH FROM interval_col))
                    extract_expr = exp.Extract(
                        this=exp.Var(this="EPOCH"),
                        expression=arg
                    )
                    node.set("this", extract_expr)
                    logger.debug(f"Transformed AVG({col_name}) to AVG(EXTRACT(EPOCH FROM {col_name}))")
        
        return node
