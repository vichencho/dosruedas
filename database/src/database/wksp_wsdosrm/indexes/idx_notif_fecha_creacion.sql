create index wksp_wsdosrm.idx_notif_fecha_creacion on
    wksp_wsdosrm.drm_tnotificacion (
        notif_fecha_creacion
    );


-- sqlcl_snapshot {"hash":"a01339bd2358a6eb94a9dd290cff281d8e735c86","type":"INDEX","name":"IDX_NOTIF_FECHA_CREACION","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>IDX_NOTIF_FECHA_CREACION</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>DRM_TNOTIFICACION</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>NOTIF_FECHA_CREACION</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}