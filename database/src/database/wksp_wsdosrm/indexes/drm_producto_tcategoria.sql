create index wksp_wsdosrm.drm_producto_tcategoria on
    wksp_wsdosrm.drm_tproducto (
        producto_tcategoria
    );


-- sqlcl_snapshot {"hash":"7c495a3811ef7e3a126f4ad16dec07385b1b04db","type":"INDEX","name":"DRM_PRODUCTO_TCATEGORIA","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>DRM_PRODUCTO_TCATEGORIA</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>DRM_TPRODUCTO</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>PRODUCTO_TCATEGORIA</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}