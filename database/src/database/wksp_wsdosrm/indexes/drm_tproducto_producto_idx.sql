create index wksp_wsdosrm.drm_tproducto_producto_idx on
    wksp_wsdosrm.drm_tproducto (
        producto_producto
    );


-- sqlcl_snapshot {"hash":"9b09982e47a53a8089aa5245f3f04c93e2758fa2","type":"INDEX","name":"DRM_TPRODUCTO_PRODUCTO_IDX","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>DRM_TPRODUCTO_PRODUCTO_IDX</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>DRM_TPRODUCTO</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>PRODUCTO_PRODUCTO</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}