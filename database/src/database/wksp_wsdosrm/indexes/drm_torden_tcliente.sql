create index wksp_wsdosrm.drm_torden_tcliente on
    wksp_wsdosrm.drm_torden (
        orden_tcliente
    );


-- sqlcl_snapshot {"hash":"5e630f7a41b8eab9f2f3b2c064e9a3049e5e9a40","type":"INDEX","name":"DRM_TORDEN_TCLIENTE","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>DRM_TORDEN_TCLIENTE</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>DRM_TORDEN</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>ORDEN_TCLIENTE</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}