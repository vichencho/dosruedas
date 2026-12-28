create index wksp_wsdosrm.drm_producto_tmarca on
    wksp_wsdosrm.drm_tproducto (
        producto_tmarca
    );


-- sqlcl_snapshot {"hash":"ab75b47691e911600619e3003e291d0b5fe3357b","type":"INDEX","name":"DRM_PRODUCTO_TMARCA","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>DRM_PRODUCTO_TMARCA</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>DRM_TPRODUCTO</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>PRODUCTO_TMARCA</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}